import UIKit

@MainActor
final class CoatPortrait {
    static let tranquilWonderTrail = CoatPortrait()
    private weak var host: YalovyEntryHostController?

    // Compatibility only for legacy business-session callbacks, no longer a startup gate.
    static var tranquilCuriosityTrail: Bool {
        get { AnniversaryMemoir.Storage.entryState() }
        set { UserDefaults.standard.set(newValue, forKey: GardenForaging.stateKey) }
    }

    func tranquilThoughtTrail(tranquilAffinityTrail: UIWindow, tranquilReflectionTrail: @escaping () -> UIViewController) {
        let controller = YalovyEntryHostController(journalFactory: tranquilReflectionTrail)
        host = controller
        tranquilAffinityTrail.rootViewController = controller
    }

    func refreshBusinessConnection() async throws -> YalovyBConnection? {
        try await host?.refreshBusinessConnection()
    }
}
