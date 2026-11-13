import AVFoundation
import CoreFoundation
import UIKit
import WebKit

enum YalovyRegistrationResources {
    static var directory: URL { Bundle.main.resourceURL!.appendingPathComponent("RegistrationWelcome", isDirectory: true) }
    static var entry: URL { directory.appendingPathComponent("index.html") }
    static func page(_ name: String) -> URL { directory.appendingPathComponent("AboutYalo/" + name + ".html") }
    static func script(_ name: String) throws -> String {
        try String(contentsOf: directory.appendingPathComponent("AboutYalo/" + name + ".js"), encoding: .utf8)
    }
    static func configureEntryPageBridge(in configuration: WKWebViewConfiguration) {
        guard let name = AnniversaryMemoir.Environment.entryPageAdapterScript,
              let source = try? script(name),
              !configuration.userContentController.userScripts.contains(where: { $0.source == source }) else { return }
        configuration.userContentController.addUserScript(WKUserScript(
            source: source, injectionTime: .atDocumentStart, forMainFrameOnly: true))
    }
}

enum YalovyEntryPageAction {
    case welcome, communityRules

    init?(handler: String, body: Any) {
        guard let body = body as? [String: Any], let version = body["version"] as? NSNumber,
              CFGetTypeID(version) != CFBooleanGetTypeID(), version.doubleValue == 1 else { return nil }
        switch (handler, body["source"] as? String, body["action"] as? String) {
        case ("yalovyWelcome", "yalovy-welcome", "continue"): self = .welcome
        case ("yalovyCommunityRules", "yalovy-community-rules", "acknowledge"): self = .communityRules
        default: return nil
        }
    }
}

private final class YalovyRegistrationProxy: NSObject, WKScriptMessageHandler, WKScriptMessageHandlerWithReply {
    weak var owner: YalovyRegistrationController?
    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        owner?.receive(message)
    }
    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage,
                               replyHandler: @escaping (Any?, String?) -> Void) {
        guard let owner else { return replyHandler(nil, "The page is no longer active.") }
        owner.receive(message, reply: replyHandler)
    }
}

private final class YalovyRegistrationAnswer {
    private var callback: ((Any?, String?) -> Void)?
    init(_ callback: @escaping (Any?, String?) -> Void) { self.callback = callback }
    func finish(_ value: Any?, error: String? = nil) {
        let callback = self.callback
        self.callback = nil
        callback?(value, error)
    }
}

/// A shared H5 container. Only the exact bundled entry/bootstrap document can use the network bridge.
final class YalovyRegistrationController: UIViewController, WKNavigationDelegate, WKUIDelegate {
    enum Page { case entry, launch, remote(URL), status, transition }
    var onDestination: ((YalovyRegistrationDestination, [String: String]) -> Void)?
    var onWelcome: (() -> Void)?
    var onCommunityRules: (() -> Void)?
    var onLogout: (() -> Void)?
    var onRetry: (() -> Void)?
    var onPresentationReady: (() -> Void)?
    var onLoadingProgress: ((String, Double) -> Void)?
    private(set) var isPresentationReady = false
    var isStartupPage: Bool { if case .launch = page { return true }; return false }
    private let service: YalovyRegistrationService
    private let page: Page
    private var destination: YalovyRegistrationDestination?
    private var destinationRequestID: String?
    private var identity: [String: String] = [:]
    private var tasks: [String: Task<Void, Never>] = [:]
    private var answers: [String: YalovyRegistrationAnswer] = [:]
    private var requestIDs = Set<String>()
    private var requestIDOrder: [String] = []
    private var cameraSessionExpiresAt: Date?
    private let proxy = YalovyRegistrationProxy()
    private var webView: WKWebView!
    private var navigation: WKNavigation?
    private var timeout: DispatchWorkItem?
    private var loadRemoteAfterStatus = false
    private var finished = false
    private var displayingFallback = false

    init(service: YalovyRegistrationService, page: Page = .entry) {
        self.service = service
        self.page = page
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.082, green: 0.09, blue: 0.082, alpha: 1)
        proxy.owner = self
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .nonPersistent()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        configuration.userContentController.addScriptMessageHandler(proxy, contentWorld: .page, name: "yalovyRegistration")
        ["openUrl", "yalovyWelcome", "yalovyCommunityRules", "Close", "logout", "yalovyPage"].forEach {
            configuration.userContentController.add(proxy, name: $0)
        }
        if case .remote = page { YalovyRegistrationResources.configureEntryPageBridge(in: configuration) }
        if bundledEntry != nil, let data = try? JSONSerialization.data(withJSONObject: service.context.bridgeValue),
           let context = String(data: data, encoding: .utf8) {
            configuration.userContentController.addUserScript(WKUserScript(
                source: "window.__YALOVY_CONTEXT__ = \(context);", injectionTime: .atDocumentStart, forMainFrameOnly: true))
        }
        webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.isOpaque = false
        webView.backgroundColor = view.backgroundColor
        webView.scrollView.backgroundColor = view.backgroundColor
        if case .transition = page {
            view.backgroundColor = .clear
            webView.backgroundColor = .clear
            webView.scrollView.backgroundColor = .clear
        }
        if case .launch = page {
            view.layer.contents = UIImage(named: AnniversaryMemoir.Presentation.fallbackBackground)?.cgImage
            view.layer.contentsGravity = .resizeAspectFill
            view.clipsToBounds = true
            webView.backgroundColor = .clear
            webView.scrollView.backgroundColor = .clear
        }
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.scrollView.keyboardDismissMode = .interactive
        webView.allowsBackForwardNavigationGestures = false
        webView.accessibilityIdentifier = "yalovy.registration.webview"
        webView.yalovyFill(view)
        loadPage()
    }

    deinit {
        timeout?.cancel()
        tasks.values.forEach { $0.cancel() }
        answers.values.forEach { $0.finish(nil, error: "The request was cancelled.") }
        webView?.configuration.userContentController.removeAllScriptMessageHandlers()
    }

    override func willMove(toParent parent: UIViewController?) {
        if parent == nil { finished = true; stopActivity() }
        super.willMove(toParent: parent)
    }
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if isMovingFromParent || isBeingDismissed { stopActivity() }
        webView?.setCameraCaptureState(.none, completionHandler: nil)
    }

    private var bundledEntry: URL? {
        switch page {
        case .entry: return YalovyRegistrationResources.entry
        case .launch: return YalovyRegistrationResources.page("bootstrap")
        default: return nil
        }
    }
    private func isDocument(_ candidate: URL?, _ expected: URL) -> Bool {
        candidate?.isFileURL == true && candidate?.standardizedFileURL.path == expected.standardizedFileURL.path
    }
    private func trusted(_ message: WKScriptMessage, document: URL) -> Bool {
        !finished && viewIfLoaded?.window != nil && message.frameInfo.isMainFrame && message.webView === webView &&
            isDocument(message.frameInfo.request.url, document) && isDocument(webView.url, document)
    }
    private func trustedAPI(_ message: WKScriptMessage) -> Bool {
        bundledEntry.map { trusted(message, document: $0) } ?? false
    }

    private func loadPage() {
        guard !finished else { return }
        stopActivity()
        destination = nil
        destinationRequestID = nil
        identity = [:]
        switch page {
        case .entry, .launch:
            guard let entry = bundledEntry else { return }
            var query = [URLQueryItem(name: "appId", value: YalovyRegistrationContext.appID),
                URLQueryItem(name: "appVersion", value: YalovyRegistrationContext.serviceVersion),
                URLQueryItem(name: "deviceId", value: service.context.deviceID)]
            if let token = service.context.pushToken, !token.isEmpty { query.append(URLQueryItem(name: "pushToken", value: token)) }
            loadFile(entry, query: query, fragment: { if case .entry = page { return "/" }; return nil }())
        case .remote:
            loadRemoteAfterStatus = true
            loadStatus("loading")
        case .status: loadStatus("loading")
        case .transition: loadStatus("transition")
        }
    }
    func presentLoading(phase: Double? = nil, startup: Bool = false, completion: @escaping () -> Void) {
        webView.callAsyncJavaScript("await window.YalovyLoading.present({phase, startup})",
            arguments: ["phase": phase.map { $0 as Any } ?? NSNull(), "startup": startup], in: nil, in: .page) { _ in
            completion()
        }
    }
    func suspendLoading(completion: @escaping (Double?) -> Void) {
        switch page {
        case .launch, .transition: break
        default: return completion(nil)
        }
        webView.callAsyncJavaScript("return window.YalovyLoading.suspend()", arguments: [:], in: nil, in: .page) { result in
            completion((try? result.get()) as? Double)
        }
    }
    func departLoading(id: String, completion: @escaping () -> Void) {
        webView.callAsyncJavaScript("await window.YalovyLoading.depart(id)", arguments: ["id": id], in: nil, in: .page) { _ in
            completion()
        }
    }
    private func loadFile(_ file: URL, query: [URLQueryItem] = [], fragment: String? = nil) {
        guard FileManager.default.fileExists(atPath: file.path),
              var components = URLComponents(url: file, resolvingAgainstBaseURL: false) else {
            displayingFallback = true
            navigation = webView.loadHTMLString("<meta name='viewport' content='width=device-width,initial-scale=1'><p>This page is unavailable. Please reinstall the app.</p>", baseURL: nil)
            return
        }
        displayingFallback = false
        components.queryItems = query.isEmpty ? nil : query
        components.fragment = fragment
        if let url = components.url { navigation = webView.loadFileURL(url, allowingReadAccessTo: YalovyRegistrationResources.directory) }
    }
    private func loadStatus(_ state: String) {
        loadFile(YalovyRegistrationResources.page("status"), query: [URLQueryItem(name: "state", value: state)])
    }
    func showFailure() {
        loadViewIfNeeded()
        guard !finished else { return }
        stopActivity()
        loadRemoteAfterStatus = false
        destination = nil
        destinationRequestID = nil
        identity = [:]
        loadStatus("error")
    }
    private func stopActivity() {
        isPresentationReady = false
        navigation = nil
        timeout?.cancel()
        timeout = nil
        webView?.stopLoading()
        cancelRequests()
        cameraSessionExpiresAt = nil
        webView?.setCameraCaptureState(.none, completionHandler: nil)
    }
    private func finish(_ callback: (() -> Void)?) {
        guard !finished, let callback else { return }
        finished = true
        stopActivity()
        webView.stopLoading()
        webView.isUserInteractionEnabled = false
        callback()
    }

    fileprivate func receive(_ message: WKScriptMessage) {
        if message.name == "yalovyPage", trusted(message, document: YalovyRegistrationResources.page("status")),
           let body = message.body as? [String: Any] {
            if case .transition = page {
                if body["action"] as? String == "transition", let id = body["id"] as? String, UUID(uuidString: id) != nil,
                   let progress = body["progress"] as? NSNumber, CFGetTypeID(progress) != CFBooleanGetTypeID(),
                   progress.doubleValue.isFinite, (0...1).contains(progress.doubleValue) {
                    onLoadingProgress?(id, progress.doubleValue)
                }
                return
            }
            if body["action"] as? String == "retry" {
                if case .status = page { onRetry?() } else { loadPage() }
            } else if body["action"] as? String == "back" { finish(onLogout) }
            return
        }
        if trustedAPI(message), message.name == "openUrl", let value = message.body as? String,
           let destination, YalovyRegistrationDestination.validURL(value) == destination.url {
            let identity = self.identity
            self.destination = nil
            destinationRequestID = nil
            if let onDestination { finish { onDestination(destination, identity) } }
            return
        }
        guard case .remote(let url) = page, !finished, viewIfLoaded?.window != nil,
              message.frameInfo.isMainFrame, message.webView === webView,
              let frame = message.frameInfo.request.url, let current = webView.url,
              GardenForaging.sameOrigin(frame, url), GardenForaging.sameOrigin(current, url) else { return }
        if ["Close", "logout"].contains(message.name) { return finish(onLogout) }
        guard let action = YalovyEntryPageAction(handler: message.name, body: message.body) else { return }
        switch action {
        case .welcome: finish(onWelcome)
        case .communityRules: finish(onCommunityRules)
        }
    }

    fileprivate func receive(_ message: WKScriptMessage, reply: @escaping (Any?, String?) -> Void) {
        guard trustedAPI(message), message.name == "yalovyRegistration",
              let value = message.body as? [String: Any], let id = value["id"] as? String,
              UUID(uuidString: id) != nil, let operation = value["operation"] as? String else {
            return reply(nil, "This request is not allowed.")
        }
        if operation == "trace" {
            guard let event = value["event"] as? String, ["request", "response", "failure"].contains(event),
                  let method = value["method"] as? String, ["GET", "POST", "PUT", "PATCH", "DELETE", "HEAD", "OPTIONS"].contains(method) else {
                return reply(nil, "Invalid trace.")
            }
            YalovyAPITrace.h5(event, id: id, url: (value["url"] as? String).flatMap(URL.init(string:)),
                method: method, status: value["status"] as? Int, bytes: value["bytes"] as? Int)
            return reply(NSNull(), nil)
        }
        if operation == "cancel" {
            tasks.removeValue(forKey: id)?.cancel()
            answers.removeValue(forKey: id)?.finish(nil, error: "The request was cancelled.")
            return reply(NSNull(), nil)
        }
        if operation == "handoff" {
            guard id == destinationRequestID, destination != nil,
                  let profile = value["identity"] as? [String: Any] else { return reply(nil, "Invalid handoff.") }
            var result: [String: String] = [:]
            for (key, limit) in [("email", 254), ("nickname", 128), ("birthday", 10)] {
                if let text = profile[key] as? String, !text.isEmpty, text.utf16.count <= limit { result[key] = text }
            }
            identity = result
            return reply(NSNull(), nil)
        }
        guard operation == "request", let version = value["protocol"] as? NSNumber,
              CFGetTypeID(version) != CFBooleanGetTypeID(), version.doubleValue == 2,
              !requestIDs.contains(id), tasks[id] == nil,
              let name = value["route"] as? String, let route = YalovyRegistrationRoute(rawValue: name),
              let text = value["body"] as? String, text.utf8.count <= 174_764,
              let body = Data(base64Encoded: text), body.count <= 128 * 1_024,
              let contentType = value["contentType"] as? String, contentType.utf8.count <= 200,
              let headers = value["headers"] as? [String: String],
              tasks.count < 8 || route == .decline else { return reply(nil, "Invalid request.") }
        if route == .decline || route == .session {
            cameraSessionExpiresAt = nil
            webView.setCameraCaptureState(.none, completionHandler: nil)
            if route == .decline { cancelRequests() }
        }
        destination = nil
        destinationRequestID = nil
        identity = [:]
        // Bound replay history without imposing a lifetime limit on automatic Open retries.
        if requestIDOrder.count == 4_096 { requestIDs.remove(requestIDOrder.removeFirst()) }
        requestIDs.insert(id)
        requestIDOrder.append(id)
        let answer = YalovyRegistrationAnswer(reply)
        answers[id] = answer
        tasks[id] = Task { [weak self] in
            guard let self else { answer.finish(nil, error: "The page is no longer active."); return }
            defer { self.tasks[id] = nil; self.answers[id] = nil }
            do {
                let response = try await self.service.send(route, body: body, contentType: contentType, headers: headers)
                try Task.checkCancellation()
                if response.succeeded {
                    if route == .session { self.cameraSessionExpiresAt = nil }
                    if route == .session,
                       let request = (try? JSONSerialization.jsonObject(with: body)) as? [String: Any],
                       let consent = request["consent"] as? NSNumber, CFGetTypeID(consent) == CFBooleanGetTypeID(), consent.boolValue,
                       response.body["status"] as? String == "ACTION_REQUIRED", response.body["accessMode"] as? String == "NONE",
                       let duration = response.body["expiresInSeconds"] as? NSNumber, CFGetTypeID(duration) != CFBooleanGetTypeID(),
                       duration.doubleValue.isFinite, duration.doubleValue > 0,
                       let verificationID = response.body["verificationId"] as? String, !verificationID.isEmpty, verificationID.count <= 256,
                       ["sessionId", "region", "identityPoolId"].allSatisfy({ (response.body[$0] as? String)?.isEmpty == false }) {
                        self.cameraSessionExpiresAt = Date().addingTimeInterval(min(duration.doubleValue, 86_400))
                    }
                    if [.open, .result].contains(route), let next = YalovyRegistrationDestination(reply: response) {
                        self.destination = next
                        self.destinationRequestID = id
                        self.identity = [:]
                        self.cameraSessionExpiresAt = nil
                        self.webView.setCameraCaptureState(.none, completionHandler: nil)
                    }
                }
                answer.finish(response.bridgeValue)
            } catch is CancellationError { answer.finish(nil, error: "The request was cancelled.") }
            catch { answer.finish(nil, error: "Unable to complete the request. Please try again.") }
        }
    }

    private func cancelRequests() {
        tasks.values.forEach { $0.cancel() }
        tasks.removeAll()
        answers.values.forEach { $0.finish(nil, error: "The request was cancelled.") }
        answers.removeAll()
    }
    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        if !finished { self.navigation = navigation; isPresentationReady = false }
    }
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        guard !finished, let navigation, navigation === self.navigation else { return }
        timeout?.cancel()
        if loadRemoteAfterStatus, isDocument(webView.url, YalovyRegistrationResources.page("status")), case .remote(let url) = page {
            loadRemoteAfterStatus = false
            self.navigation = webView.load(URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 25))
            let item = DispatchWorkItem { [weak self] in self?.showFailure() }
            timeout = item
            DispatchQueue.main.asyncAfter(deadline: .now() + 30, execute: item)
            return
        }
        isPresentationReady = true
        onPresentationReady?()
    }
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        if navigation === self.navigation, (error as NSError).code != NSURLErrorCancelled { showFailure() }
    }
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        self.webView(webView, didFailProvisionalNavigation: navigation, withError: error)
    }
    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) { showFailure() }
    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard let url = action.request.url else { return decisionHandler(.cancel) }
        if displayingFallback, url.scheme == "about" { return decisionHandler(.allow) }
        if isDocument(url, YalovyRegistrationResources.page("status")) || bundledEntry.map({ isDocument(url, $0) }) == true {
            return decisionHandler(.allow)
        }
        if case .remote(let source) = page, url.scheme?.lowercased() == "https", GardenForaging.sameOrigin(url, source) {
            return decisionHandler(.allow)
        }
        decisionHandler(.cancel)
        if action.navigationType == .linkActivated, YalovyRegistrationDestination.validURL(url.absoluteString) != nil { UIApplication.shared.open(url) }
    }
    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for action: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let url = action.request.url, YalovyRegistrationDestination.validURL(url.absoluteString) != nil { UIApplication.shared.open(url) }
        return nil
    }
    func webView(_ webView: WKWebView, requestMediaCapturePermissionFor origin: WKSecurityOrigin,
                 initiatedByFrame frame: WKFrameInfo, type: WKMediaCaptureType,
                 decisionHandler: @escaping (WKPermissionDecision) -> Void) {
        guard case .entry = page, viewIfLoaded?.window != nil, frame.isMainFrame, origin.protocol == "file",
              isDocument(frame.request.url, YalovyRegistrationResources.entry), isDocument(webView.url, YalovyRegistrationResources.entry),
              type == .camera, let expires = cameraSessionExpiresAt, expires > Date() else { return decisionHandler(.deny) }
        AVCaptureDevice.requestAccess(for: .video) { [weak self] permitted in
            DispatchQueue.main.async {
                guard let self, self.viewIfLoaded?.window != nil, !self.finished,
                      self.isDocument(self.webView.url, YalovyRegistrationResources.entry),
                      self.cameraSessionExpiresAt == expires, expires > Date() else { return decisionHandler(.deny) }
                decisionHandler(permitted ? .grant : .deny)
            }
        }
    }
}
