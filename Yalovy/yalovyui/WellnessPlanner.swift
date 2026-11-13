import UIKit
import UserNotifications

final class WellnessPlanner: NSObject, UNUserNotificationCenterDelegate {
    static let velvetWonderTrail = WellnessPlanner()
    func velvetThoughtTrail(velvetFeelingTrail: Data) {
        let token = velvetFeelingTrail.map { String(format: "%02x", $0) }.joined()
        UserDefaults.standard.set(token, forKey: GardenForaging.pushKey)
    }
    func velvetExpressionTrail() {
        Task { await SeasonalKeepsake.crystalDreamCanvas.luminousPath() }
    }
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                               withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound, .badge])
    }
}
