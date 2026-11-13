import UIKit

@MainActor
final class CoatPortrait {
    static let tranquilWonderTrail = CoatPortrait()
    private weak var host: YalovyEntryHostController?

    func tranquilThoughtTrail(tranquilAffinityTrail: UIWindow, tranquilReflectionTrail: @escaping () -> UIViewController) {
        let controller = YalovyEntryHostController(journalFactory: tranquilReflectionTrail)
        host = controller
        tranquilAffinityTrail.rootViewController = controller
    }

    func refreshBusinessConnection() async throws -> YalovyBConnection? {
        try await host?.refreshBusinessConnection()
    }
}
