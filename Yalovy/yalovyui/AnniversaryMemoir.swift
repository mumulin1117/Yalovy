import Foundation

/// 正式环境配置；登录注册、B 消息与支付统一从这里读取。
enum AnniversaryMemoir {
    #warning("【新项目接入】登录注册：核对域名和 App ID，版本跟随 App Version，H5 使用原始 v2 协议。")
    enum Registration {
        static let baseURL = URL(string: "https://yalovymuse.online")!
        static let appID = "39400055"
        static let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.0"
        static let environment = "normal"
    }

    #warning("【新项目接入】B 协议：核对域名、订阅就绪/验单路径、收发消息及字段；商品 ID 由后台下发。")
    enum Environment {
        static let apiBaseURL = URL(string: "https://yalo.zuid600r.link")!
    }

    enum API {
        static let bootstrapPath = "/yalovy/houette/start" // 订阅就绪通知，非启动分流接口。
        static let confirmationPath = "/yalovy/houette/check"
        static let method = "POST"
        static let timeout: TimeInterval = 20
       

        enum Request {
            static let deviceID = "markerFluency"
            static let appVersion = "lengthMeasure"
            static let pushToken = "circumferenceGauge"
            static let acknowledgment = "inhibitionPractice"
            static let acknowledgmentValue = 2
            static let transactionID = "colorSaturation"
            static let receipt = "silhouetteFraming"
            static let orderID = "callbackResult"
        }

        // 仅空 JSON 对象 {} 表示验单成功。
        static func acceptsConfirmation(_ payload: [String: Any]) -> Bool { payload.isEmpty }
    }

    enum Bridge {
        static let data = "data"
        static let purchaseSelector = "growthAlmanac"
        static let closeSelector = purchaseSelector
        static let openSelector = purchaseSelector
        static let forwardSelector = purchaseSelector
        static let purchaseAction = "coatSoftness"
        static let closeAction = "fitnessBaseline"
        static let openAction = "assimilationRate"
        static let forwardAction = "Wellbeing"
        static let directCloseHandler = "Close"
        static let productID = "nutrientMatrix"
        static let orderID = "growthTrajectory"
        static let externalURL = "coatSheen"
    }

    enum Callback {
        static let event = "event"
        static let purchaseEvent = "payResult"
        static let orderID = "callbackResult"
        static let productID = "productId"
        static let success = "success"
        static let status = "status"
        static let message = "message"
        static let reason = "reason"
        static let openEvent = "nativeOpenState"
        static let openState = "state"
        static let source = "source"
        static let nativeSource = "native"
    }

    // 原生能力及项目资源。
    enum Network {
        static let externalSchemes = ["https", "http", "itms-apps"]
    }

    #warning("【新项目接入】持久化：核对订单/推送缓存、Bundle ID 兜底与 Keychain 命名空间；同一已发布 App 必须保留历史键及 suffix，不清空订单或重新生成设备号。")
    enum Storage {
        // 【历史数据】保留已发布版本的订单键，继续恢复正式待补单记录。
        static let purchaseRecordsKey = "yalovy.b.purchases"
        static let pushTokenKey = "yalovy.b.pushToken"
        // 【新项目必核对】【历史数据】保留现有设备身份，优先使用实际 Bundle ID。
        static let fallbackBundleID = "com.petsshareing.yalovy"
        static let legacyFallbackBundleID = "com.petsshareing.yalovy"
        static let legacyServiceSuffix = ".yalovy"
        static let deviceAccountSuffix = ".yalovy.device"
        static let legacyDeviceAccountSuffix = ".yalovy.device.id"
        // 设备标识写入当前 App 的 Keychain，避免使用参考项目固定设备号。
        static let deviceIDSuffix = "-yalovy"
    }

    #warning("【新项目接入】品牌资源：核对 Assets 名称、RegistrationWelcome 主题/图片和 B H5 配套的安全区 CSS 变量；替换品牌时保留资源引用与消息协议。")
    enum Presentation {
        // 【新项目必核对】本地 Assets.xcassets 必须包含以下资源。
        static let loadingBackground = "fallbackBackground"
        static let fallbackBackground = "LaunchImage"
        static let purchaseAccessibilityID = "yalovy.b.purchaseResult"
        // 【协议联动】与当前工程及 2170e6e 一致的 B 页安全区 CSS 变量名。
        static let safeAreaTopCSS = "--cozyBackgroundDollnoro"
        static let safeAreaBottomCSS = "--winterBackgroundDollpavo"
    }
}

import UIKit
import UserNotifications

#warning("【新项目接入】工程集成：目标 AppDelegate 需接入 configureYalovyBServices、APNs/前台回调；核对 Bundle ID、签名、推送、内购商品及相机/麦克风权限，详见 ProjectIntegration.md。")
extension AppDelegate: UNUserNotificationCenterDelegate {
    func configureYalovyBServices() {
        SeasonalKeepsake.crystalDreamCanvas.gentleMood()
        UNUserNotificationCenter.current().delegate = WellnessPlanner.velvetWonderTrail
    }

    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        WellnessPlanner.velvetWonderTrail.velvetThoughtTrail(velvetFeelingTrail: deviceToken)
    }
    func applicationDidBecomeActive(_ application: UIApplication) {
        WellnessPlanner.velvetWonderTrail.velvetExpressionTrail()
    }
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any],
                     fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        completionHandler(.noData)
    }
}
