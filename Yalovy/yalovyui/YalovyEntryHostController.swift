import UIKit

/// Native navigation boundary; API protocols and the launch flow live in AboutYalo.
final class YalovyEntryHostController: UIViewController {
    private let journalFactory: () -> UIViewController
    private var service: YalovyRegistrationService
    private var current: UIViewController?
    private var covering: UIViewController?
    private var loading: YalovyRegistrationController?
    private var routeTask: Task<Void, Never>?
    private var revealTimeout: DispatchWorkItem?
    private var revealID: String?
    private var generation = 0
    private var identity: [String: String] = [:]

    init(journalFactory: @escaping () -> UIViewController) {
        self.journalFactory = journalFactory
        service = Self.makeService()
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { nil }
    deinit { routeTask?.cancel(); revealTimeout?.cancel() }

    private static func makeService() -> YalovyRegistrationService {
        YalovyRegistrationService(context: .init(deviceID: PetAlmanac.dawnImaginationCanvas(),
            pushToken: GardenForaging.text(UserDefaults.standard.string(forKey: GardenForaging.pushKey))))
    }
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.082, green: 0.09, blue: 0.082, alpha: 1)
        showWeb(.launch)
    }

    private func display(_ child: UIViewController) {
        generation += 1
        cancelReveal()
        routeTask?.cancel()
        routeTask = nil
        let previous = covering ?? current
        if let current, current !== previous {
            current.willMove(toParent: nil)
            current.view.removeFromSuperview()
            current.removeFromParent()
        }
        if let navigation = current as? UINavigationController {
            navigation.viewControllers.compactMap { $0 as? BirthdayKeepsake }.forEach { $0.gentleExpressionBeacon() }
        }
        if covering == nil { previous?.willMove(toParent: nil) }
        previous?.view.layer.removeAllAnimations()
        previous?.view.alpha = 1
        previous?.view.endEditing(true)
        previous?.view.isUserInteractionEnabled = false
        previous?.view.accessibilityElementsHidden = true
        covering = previous
        current = child
        let generation = self.generation
        var presented = false
        let ready: () -> Void = { [weak self, weak child] in
            DispatchQueue.main.async {
                guard let self, let child, self.current === child,
                      self.generation == generation, !presented else { return }
                presented = true
                guard let cover = self.covering else {
                    self.hideLoading()
                    child.view.isUserInteractionEnabled = true
                    child.view.accessibilityElementsHidden = false
                    return
                }
                self.reveal(child, over: cover, generation: generation)
            }
        }
        if let page = child as? YalovyRegistrationController { page.onPresentationReady = ready }
        if let journal = child as? YalovyJournalSessionController { journal.onPresentationReady = ready }
        if let navigation = child as? UINavigationController,
           let page = navigation.viewControllers.first as? BirthdayKeepsake {
            page.onPresentationReady = ready
        }
        addChild(child)
        child.view.yalovyFill(view)
        child.view.isUserInteractionEnabled = false
        child.view.accessibilityElementsHidden = true
        if let previous { view.insertSubview(child.view, belowSubview: previous.view) }
        if let loading { view.bringSubviewToFront(loading.view) }
        child.didMove(toParent: self)
    }

    private func cancelReveal() {
        revealID = nil
        revealTimeout?.cancel()
        revealTimeout = nil
        loading?.onLoadingProgress = nil
        loading?.onPresentationReady = nil
    }

    private func hideLoading() {
        loading?.suspendLoading { _ in }
        loading?.view.isHidden = true
        loading?.view.accessibilityElementsHidden = true
        loading?.view.alpha = 1
    }

    private func loadingController() -> YalovyRegistrationController {
        if let loading { return loading }
        let overlay = YalovyRegistrationController(service: service, page: .transition)
        loading = overlay
        addChild(overlay)
        overlay.view.yalovyFill(view)
        overlay.view.isHidden = true
        overlay.view.accessibilityElementsHidden = true
        overlay.didMove(toParent: self)
        return overlay
    }

    private func showLoading(source: YalovyRegistrationController? = nil, revealID id: String? = nil, completion: @escaping () -> Void) {
        let overlay = loadingController()
        let generation = self.generation
        let present: (Double?) -> Void = { [weak self, weak overlay] phase in
            guard let self, let overlay, self.generation == generation, id == nil || self.revealID == id else { return }
            overlay.view.layer.removeAllAnimations()
            overlay.view.alpha = 1
            overlay.view.isHidden = false
            overlay.view.accessibilityElementsHidden = false
            self.view.bringSubviewToFront(overlay.view)
            overlay.presentLoading(phase: phase, startup: source?.isStartupPage == true) { [weak self] in
                guard let self, self.generation == generation, id == nil || self.revealID == id else { return }
                completion()
            }
        }
        let begin: () -> Void = { [weak self, weak overlay] in
            guard let self, let overlay, self.generation == generation, id == nil || self.revealID == id else { return }
            overlay.onPresentationReady = nil
            if let source { source.suspendLoading(completion: present) } else { present(nil) }
        }
        if overlay.isPresentationReady { begin() } else { overlay.onPresentationReady = begin }
    }

    private func reveal(_ child: UIViewController, over cover: UIViewController, generation: Int) {
        let id = UUID().uuidString
        revealID = id
        view.layoutIfNeeded()
        child.view.transform = CGAffineTransform(translationX: view.bounds.width + 18, y: 0)
        view.insertSubview(child.view, aboveSubview: cover.view)
        if let loading { view.bringSubviewToFront(loading.view) }
        let finish: () -> Void = { [weak self, weak child] in
            guard let self, let child, self.current === child,
                  self.generation == generation, self.revealID == id else { return }
            self.cancelReveal()
            child.view.transform = .identity
            cover.view.removeFromSuperview()
            cover.removeFromParent()
            self.covering = nil
            self.hideLoading()
            child.view.isUserInteractionEnabled = true
            child.view.accessibilityElementsHidden = false
        }
        if UIAccessibility.isReduceMotionEnabled { finish(); return }
        // This fallback only bounds the visual handoff after the business page is ready.
        let timeout = DispatchWorkItem(block: finish)
        revealTimeout = timeout
        DispatchQueue.main.asyncAfter(deadline: .now() + 4, execute: timeout)
        let begin: () -> Void = { [weak self, weak child] in
            guard let self, let child, self.current === child,
                  self.generation == generation, self.revealID == id, let overlay = self.loading else { return }
            self.view.bringSubviewToFront(overlay.view)
            var lastProgress = 0.0
            overlay.onLoadingProgress = { [weak self, weak child] receivedID, progress in
                guard let self, let child, self.current === child, self.generation == generation,
                      self.revealID == id, receivedID == id, progress.isFinite,
                      (0...1).contains(progress), progress >= lastProgress else { return }
                lastProgress = progress
                child.view.transform = CGAffineTransform(translationX: (self.view.bounds.width + 18) * (1 - progress), y: 0)
            }
            overlay.departLoading(id: id, completion: finish)
        }
        if let loading, !loading.view.isHidden, loading.isPresentationReady { begin() }
        else { showLoading(source: cover as? YalovyRegistrationController, revealID: id, completion: begin) }
    }

    private func withLoading(_ action: @escaping () -> Void) {
        generation += 1
        cancelReveal()
        routeTask?.cancel()
        routeTask = nil
        current?.view.endEditing(true)
        current?.view.isUserInteractionEnabled = false
        current?.view.accessibilityElementsHidden = true
        showLoading(completion: action)
    }

    private func showEntry() { identity = [:]; showWeb(.entry) }
    private func showWeb(_ page: YalovyRegistrationController.Page) {
        service = Self.makeService()
        let controller = YalovyRegistrationController(service: service, page: page)
        controller.onDestination = { [weak self, weak controller] destination, profile in
            guard let self, let controller, self.current === controller else { return }
            self.identity = profile
            if case .launch = page { self.open(destination) }
            else { self.withLoading { [weak self] in self?.open(destination) } }
        }
        controller.onWelcome = { [weak self] in self?.withLoading { [weak self] in self?.showEntry() } }
        controller.onCommunityRules = { [weak self] in self?.withLoading { [weak self] in self?.showJournal() } }
        controller.onLogout = { [weak self] in self?.withLoading { [weak self] in self?.showEntry() } }
        display(controller)
    }

    private func open(_ destination: YalovyRegistrationDestination) {
        routeTask?.cancel()
        let generation = self.generation
        routeTask = Task { [weak self] in
            guard let self else { return }
            let connection = try? await self.service.businessConnection(for: destination)
            guard !Task.isCancelled, self.generation == generation else { return }
            if let connection {
                let controller = BirthdayKeepsake(configuration: connection, manual: false, webView: nil,
                    reconnect: { [weak self] in self?.showWeb(.launch) })
                controller.onLogout = { [weak self] in self?.withLoading { [weak self] in self?.showEntry() } }
                controller.onWelcome = { [weak self] in self?.withLoading { [weak self] in self?.showEntry() } }
                controller.onCommunityRules = { [weak self] in self?.withLoading { [weak self] in self?.showJournal() } }
                let navigation = UINavigationController(rootViewController: controller)
                navigation.setNavigationBarHidden(true, animated: false)
                self.display(navigation)
            } else {
                self.showWeb(.remote(destination.url))
            }
        }
    }

    private func showJournal() {
        let controller = YalovyJournalSessionController(journal: journalFactory(), service: service, identity: identity)
        controller.onRetry = { [weak self, weak controller] in
            guard let self, let controller, self.current === controller else { return }
            self.withLoading { [weak self] in self?.showJournal() }
        }
        controller.onLogout = { [weak self, weak controller] in
            guard let self, let controller, self.current === controller else { return }
            self.withLoading { [weak self] in self?.showEntry() }
        }
        display(controller)
    }

    func refreshBusinessConnection() async throws -> YalovyBConnection? {
        let reply = try await service.sendOpen()
        guard let destination = YalovyRegistrationDestination(reply: reply) else { return nil }
        return try await service.businessConnection(for: destination)
    }
}
