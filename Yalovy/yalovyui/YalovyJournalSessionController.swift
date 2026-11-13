import UIKit
import WebKit

private final class YalovyJournalSessionProxy: NSObject, WKScriptMessageHandler {
    weak var owner: YalovyJournalSessionController?
    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) { owner?.receive(message) }
}

/// Preserves the original A controller and storage; AboutYalo performs the account handoff.
final class YalovyJournalSessionController: UIViewController {
    var onLogout: (() -> Void)?
    var onRetry: (() -> Void)?
    var onPresentationReady: (() -> Void)?
    private let journal: UIViewController
    private let identity: [String: String]
    private let cover: YalovyRegistrationController
    private let proxy = YalovyJournalSessionProxy()
    private weak var webView: WKWebView?
    private var entry: URL?
    private var timeout: DispatchWorkItem?
    private var entered = false
    private var failed = false
    private var retired = false

    init(journal: UIViewController, service: YalovyRegistrationService, identity: [String: String]) {
        self.journal = journal
        self.identity = identity
        cover = YalovyRegistrationController(service: service, page: .status)
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        cover.onRetry = { [weak self] in self?.onRetry?() }
        cover.onLogout = { [weak self] in self?.onLogout?() }
        cover.onPresentationReady = { [weak self] in
            guard let self, self.failed, !self.retired else { return }
            self.onPresentationReady?()
        }
        addChild(cover)
        cover.view.yalovyFill(view)
        cover.didMove(toParent: self)
        do {
            let root = try YearlyGrowthMosaic.annualKeepsake.multispeciesWellbeing()
            let entry = root.appendingPathComponent("yalovy-pet-shell.html")
            self.entry = entry.standardizedFileURL
            let html = try String(contentsOf: entry, encoding: .utf8)
            let oldEntry = #"<script[^>]*src=["']\./yalovycheukids/yalovy-first-step\.js["'][^>]*>\s*</script>"#
            let adapted = html.replacingOccurrences(of: oldEntry, with: "", options: .regularExpression)
            if adapted != html { try adapted.write(to: entry, atomically: true, encoding: .utf8) }
            let script = try YalovyRegistrationResources.script("yalovy-journal-session")
            let data = try JSONSerialization.data(withJSONObject: identity)
            guard let profile = String(data: data, encoding: .utf8) else { throw YalovyRegistrationError.invalidRequest }
            journal.loadViewIfNeeded()
            guard let webView = Self.findWebView(journal.view) else { throw YalovyRegistrationError.unavailable }
            self.webView = webView
            proxy.owner = self
            let content = webView.configuration.userContentController
            content.add(proxy, name: "yalovyJournalSession")
            content.addUserScript(WKUserScript(source: "window.__YALOVY_PRESENTATION__ = " + profile + ";\n" + script,
                injectionTime: .atDocumentEnd, forMainFrameOnly: true))
            addChild(journal)
            journal.view.yalovyFill(view)
            view.insertSubview(journal.view, belowSubview: cover.view)
            journal.didMove(toParent: self)
            let item = DispatchWorkItem { [weak self] in self?.showFailure() }
            timeout = item
            DispatchQueue.main.asyncAfter(deadline: .now() + 16, execute: item)
        } catch { showFailure() }
    }

    private static func findWebView(_ view: UIView) -> WKWebView? {
        if let view = view as? WKWebView { return view }
        return view.subviews.lazy.compactMap { findWebView($0) }.first
    }
    private func showFailure() {
        if !entered, !retired { failed = true; timeout?.cancel(); cover.showFailure() }
    }
    override func willMove(toParent parent: UIViewController?) {
        if parent == nil {
            retired = true
            timeout?.cancel()
            webView?.configuration.userContentController.removeScriptMessageHandler(forName: "yalovyJournalSession")
        }
        super.willMove(toParent: parent)
    }
    fileprivate func receive(_ message: WKScriptMessage) {
        guard !retired, message.name == "yalovyJournalSession", message.frameInfo.isMainFrame, message.webView === webView,
              message.frameInfo.request.url?.isFileURL == true,
              message.frameInfo.request.url?.standardizedFileURL.path == entry?.path,
              let body = message.body as? [String: Any], let event = body["event"] as? String else { return }
        switch event {
        case "entered" where !entered:
            #if DEBUG
            print("[Yalovy flow] journal.entered")
            #endif
            entered = true
            timeout?.cancel()
            // The original controller's launch image must not reappear above the ready community.
            journal.view.subviews.compactMap { $0 as? UIImageView }.forEach { $0.isHidden = true }
            cover.willMove(toParent: nil)
            cover.view.removeFromSuperview()
            cover.removeFromParent()
            onPresentationReady?()
        case "logout" where entered:
            #if DEBUG
            print("[Yalovy flow] journal.logout")
            #endif
            onLogout?()
        case "failed": showFailure()
        default: break
        }
    }
    deinit {
        timeout?.cancel()
        webView?.configuration.userContentController.removeScriptMessageHandler(forName: "yalovyJournalSession")
    }
}
