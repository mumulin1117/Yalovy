import UIKit

@MainActor
final class CoatPortrait {
    static let tranquilWonderTrail = CoatPortrait()
    private weak var host: YalovyEntryHostController?

    #warning("【新项目接入】主页控制器：核对 SceneDelegate 的窗口入口和传入闭包，必须提供目标项目登录后的 A 控制器，保留现有 Host 交接流程。")
    func tranquilThoughtTrail(tranquilAffinityTrail: UIWindow, tranquilReflectionTrail: @escaping () -> UIViewController) {
        let controller = YalovyEntryHostController(journalFactory: tranquilReflectionTrail)
        host = controller
        tranquilAffinityTrail.rootViewController = controller
    }

    func refreshBusinessConnection() async throws -> YalovyBConnection? {
        try await host?.refreshBusinessConnection()
    }

    // Project-specific A resource preparation stays beside the app entry adapter.
    #warning("【新项目接入】A 资源适配：核对资源准备 API、yalovy-pet-shell.html 路径和 oldEntry 旧启动脚本匹配规则；这些是当前项目专属入口，不修改现有 A 数据。")
    static func journalEntry() throws -> URL {
        let root = try YearlyGrowthMosaic.annualKeepsake.multispeciesWellbeing()
        let entry = root.appendingPathComponent("yalovy-pet-shell.html")
        let html = try String(contentsOf: entry, encoding: .utf8)
        let oldEntry = #"<script[^>]*src=["']\./yalovycheukids/yalovy-first-step\.js["'][^>]*>\s*</script>"#
        let adapted = html.replacingOccurrences(of: oldEntry, with: "", options: .regularExpression)
        if adapted != html { try adapted.write(to: entry, atomically: true, encoding: .utf8) }
        return entry
    }
}
