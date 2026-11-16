import Foundation

private struct YalovyBRequestFieldMapping {
    let deviceID: String
    let appVersion: String
    let pushToken: String
    let acknowledgment: String
    let transactionID: String
    let receipt: String
    let orderID: String
}

private struct YalovyBIncomingMessageMapping {
    let data: String
    let purchaseSelector: String
    let closeSelector: String
    let openSelector: String
    let forwardSelector: String
    let productID: String
    let orderID: String
    let externalURL: String
    let directCloseHandler: String
}

private struct YalovyBOutgoingMessageMapping {
    let event: String
    let orderID: String
    let productID: String
    let success: String
    let status: String
    let message: String
    let reason: String
    let openEvent: String
    let openState: String
    let source: String
    let nativeSource: String
}

private struct YalovyBEventNames {
    let purchase: String
    let close: String
    let open: String
    let purchaseResult: String
    let forward: String
}

private struct YalovyRegistrationEnvironmentConfiguration {
    let baseURL: URL
    let appID: String
    let version: String? // nil 使用当前 App 的实际版本。
    let paths: [String: String]
    let headers: [String: String]
    let requestFields: [String: String]
    let responseFields: [String: String]
    let omitLoginPassword: Bool
}

private struct YalovyBEnvironmentConfiguration {
    let registration: YalovyRegistrationEnvironmentConfiguration
    let baseURL: URL
    let openPath: String
    let receiptVerificationPath: String
    let requestFields: YalovyBRequestFieldMapping
    let incomingMessages: YalovyBIncomingMessageMapping
    let outgoingMessages: YalovyBOutgoingMessageMapping
    let events: YalovyBEventNames
}

/// 启动、登录注册与 B 协议共用一处环境选择。
enum AnniversaryMemoir {
    #warning("【新项目接入】环境：核对 isDebug 的目标环境及测试入口适配脚本；此开关独立于 Xcode Debug/Release，当前值保持不变。")
    enum Environment {
        // true = test-12211337 + 测试 B；false = 现有正式接口 + normal B。
        // 此开关独立于 Xcode Debug / Release，修改后重新编译运行。
        static let isDebug = false
        static var apiBaseURL: URL { AnniversaryMemoir.current.baseURL }
        static var entryPageAdapterScript: String? { isDebug ? "yalovy-test-entry" : nil }
    }

    // test-12211337.txt Revision 1；沿用当前仅活体 H5，不增加照片上传流程。

    private static let test = YalovyBEnvironmentConfiguration(
        registration: YalovyRegistrationEnvironmentConfiguration(
            baseURL: URL(string: "https://getaway.d9venk431vi8tyj0ubz5.shop")!,
            appID: "12211337", version: nil,
            paths: ["open": "/simple3/echo/cinder/mosaic/simplex", "userStatus": "/demo9/drift/canvas/petal",
                    "session": "/spark6/simple/fresh", "result": "/calm3/echo/horizon",
                    "decline": "/practice5/tundra/simplex/tundra/canvas"],
            headers: ["appId": "calmDemoQuiet", "appVersion": "nexusPlainFable", "deviceNo": "horizonSimpleFriendly"],
            requestFields: ["appId": "rippleSimplexSample", "appVersion": "amberCinderSandbox", "deviceNo": "trialWhisperBreeze",
                "email": "pebbleCleanPebble", "password": "rippleOpenFriendly", "nickname": "sampleBreezeCinder",
                "birthday": "echoSandboxHarbor", "pushToken": "casualClearPebble", "consent": "friendlyOrbitSpark",
                "verificationId": "amberPebblePetal", "referenceImageId": "mockHorizonGentle", "reason": "gentleMosaicSmall"],
            responseFields: ["code": "glowQuietSpark", "message": "meadowWhisperFriendly", "isNewUser": "trialMosaicSandbox",
                "h5Url": "quietSimplexQuiet", "longtoken": "openSimplexHorizon", "verificationId": "amberPebblePetal",
                "status": "freshBreezeClean", "accessMode": "brightFableMini", "sessionId": "smoothSandboxAcorn",
                "region": "canvasStarterMosaic", "identityPoolId": "petalSmallSimplex", "expiresInSeconds": "lumenSparkSandbox"],
            omitLoginPassword: true
        ),
        baseURL: URL(string: "https://api.zwwtesttop.top")!,
        openPath: "/app/open",
        receiptVerificationPath: "/app/p",
        requestFields: YalovyBRequestFieldMapping(
            deviceID: "deviceNo",
            appVersion: "appVersion",
            pushToken: "pushToken",
            acknowledgment: "roomPushMsgType",
            transactionID: "transactionId",
            receipt: "payload",
            orderID: "callbackResult"
        ),
        incomingMessages: YalovyBIncomingMessageMapping(
            data: "data",
            purchaseSelector: "event",
            closeSelector: "event",
            openSelector: "event",
            forwardSelector: "event",
            productID: "batchNo",
            orderID: "orderCode",
            externalURL: "openUrl",
            directCloseHandler: "Close"
        ),
        outgoingMessages: YalovyBOutgoingMessageMapping(
            event: "event",
            orderID: "callbackResult",
            productID: "productId",
            success: "success",
            status: "status",
            message: "message",
            reason: "reason",
            openEvent: "nativeOpenState",
            openState: "state",
            source: "source",
            nativeSource: "native"
        ),
        events: YalovyBEventNames(
            purchase: "pay",
            close: "logout",
            open: "openBrowser",
            purchaseResult: "payResult",
            forward: "linkSuccessMessage"
        )
    )
    // 保留当前正式 v2 契约：原路径、原 Header、原 JSON 字节，不做别名转换。
    #warning("【新项目接入】normal：核对正式 registration 和 B 的整套配置；空映射仅适用于原字段契约，openPath 仍用于订阅就绪通知，商品 ID 由对应后台下发。")
    private static let normal = YalovyBEnvironmentConfiguration(
        registration: YalovyRegistrationEnvironmentConfiguration(
            baseURL: URL(string: "https://yalovymuse.online")!, appID: "39400055", version: "1.0.0",
            paths: [:], headers: [:], requestFields: [:], responseFields: [:], omitLoginPassword: false
        ),
        baseURL: URL(string: "https://yalo.zuid600r.link")!,
        openPath: "/yalovy/houette/start",
        receiptVerificationPath: "/yalovy/houette/check",
        requestFields: YalovyBRequestFieldMapping(
            deviceID: "markerFluency",
            appVersion: "lengthMeasure",
            pushToken: "circumferenceGauge",
            acknowledgment: "inhibitionPractice",
            transactionID: "colorSaturation",
            receipt: "silhouetteFraming",
            orderID: "callbackResult"
        ),
        incomingMessages: YalovyBIncomingMessageMapping(
            data: "data",
            purchaseSelector: "growthAlmanac",
            closeSelector: "growthAlmanac",
            openSelector: "growthAlmanac",
            forwardSelector: "growthAlmanac",
            productID: "nutrientMatrix",
            orderID: "growthTrajectory",
            externalURL: "coatSheen",
            directCloseHandler: "Close"
        ),
        outgoingMessages: YalovyBOutgoingMessageMapping(
            event: "event",
            orderID: "callbackResult",
            productID: "productId",
            success: "success",
            status: "status",
            message: "message",
            reason: "reason",
            openEvent: "nativeOpenState",
            openState: "state",
            source: "source",
            nativeSource: "native"
        ),
        events: YalovyBEventNames(
            purchase: "coatSoftness",
            close: "fitnessBaseline",
            open: "assimilationRate",
            purchaseResult: "payResult",
            forward: "Wellbeing"
        )
    )
    private static var current: YalovyBEnvironmentConfiguration { Environment.isDebug ? test : normal }

    enum Registration {
        private static var configuration: YalovyRegistrationEnvironmentConfiguration { current.registration }
        static var environment: String { Environment.isDebug ? "test" : "normal" }
        static var baseURL: URL { configuration.baseURL }
        static var appID: String { configuration.appID }
        static var version: String {
            configuration.version ?? (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.0")
        }
        static var paths: [String: String] { configuration.paths }
        static var headers: [String: String] { configuration.headers }
        static var requestFields: [String: String] { configuration.requestFields }
        static var responseFields: [String: String] { configuration.responseFields }
        static var omitLoginPassword: Bool { configuration.omitLoginPassword }
    }

    // 以下兼容入口供现有网络、WebView、支付模块复用，所有协议字符串均读取当前整套配置。
    enum API {
        static var bootstrapPath: String { current.openPath }
        static var confirmationPath: String { current.receiptVerificationPath }
        static let method = "POST"
        static let timeout: TimeInterval = 20
        static let fallbackAppVersion = "1.0"
        enum Request {
            private static var fields: YalovyBRequestFieldMapping { current.requestFields }
            static var deviceID: String { fields.deviceID }
            static var appVersion: String { fields.appVersion }
            static var pushToken: String { fields.pushToken }
            static var acknowledgment: String { fields.acknowledgment }
            static let acknowledgmentValue = 2
            static var transactionID: String { fields.transactionID }
            static var receipt: String { fields.receipt }
            static var orderID: String { fields.orderID }
        }
        // 【协议联动】两套验单接口目前均以空 JSON 对象 {} 表示确认成功，不把非空响应当作成功。
        static func acceptsConfirmation(_ payload: [String: Any]) -> Bool { payload.isEmpty }
    }

    enum Bridge {
        private static var fields: YalovyBIncomingMessageMapping { current.incomingMessages }
        static var data: String { fields.data }
        static var purchaseSelector: String { fields.purchaseSelector }
        static var purchaseAction: String { current.events.purchase }
        static var closeSelector: String { fields.closeSelector }
        static var closeAction: String { current.events.close }
        static var openSelector: String { fields.openSelector }
        static var openAction: String { current.events.open }
        static var forwardSelector: String { fields.forwardSelector }
        static var forwardAction: String { current.events.forward }
        static var directCloseHandler: String { fields.directCloseHandler }
        static var productID: String { fields.productID }
        static var orderID: String { fields.orderID }
        static var externalURL: String { fields.externalURL }
    }

    enum Callback {
        private static var fields: YalovyBOutgoingMessageMapping { current.outgoingMessages }
        static var event: String { fields.event }
        static var purchaseEvent: String { current.events.purchaseResult }
        static var orderID: String { fields.orderID }
        static var productID: String { fields.productID }
        static var success: String { fields.success }
        static var status: String { fields.status }
        static var message: String { fields.message }
        static var reason: String { fields.reason }
        static var openEvent: String { fields.openEvent }
        static var openState: String { fields.openState }
        static var source: String { fields.source }
        static var nativeSource: String { fields.nativeSource }
        // verified/pending/failed/cancelled 等支付状态值继续使用原有状态机约定。
    }

    enum Diagnostics {
        static let startupLogsEnabled = Environment.isDebug
        static func startup(_ metric: String, value: Any? = nil) {
            guard startupLogsEnabled else { return }
            print("[Yalovy B startup] \(metric)\(value.map { "=\($0)" } ?? "")")
        }
        static func elapsed(_ metric: String, since start: TimeInterval) {
            guard startupLogsEnabled else { return }
            startup(metric, value: (ProcessInfo.processInfo.systemUptime - start) * 1000)
        }
    }

    // 以下为两套环境共用的原生能力及项目资源，按模板保留在协议映射块之外。
    enum Network {
        static let externalSchemes = ["https", "http", "itms-apps"]
    }

    #warning("【新项目接入】持久化：核对订单/推送缓存、Bundle ID 兜底与 Keychain 命名空间；同一已发布 App 必须保留历史键及 suffix，不清空订单或重新生成设备号。")
    enum Storage {
        // 【历史数据】正式订单继续读取旧键；测试订单单独保存，绝不向测试接口提交正式补单。
        static let legacySharedStateKey = "yalovy.b.purchases"
        static let productionPurchaseRecordsKey = legacySharedStateKey
        static let testPurchaseRecordsKey = "yalovy.b.purchases.debug"
        static var purchaseRecordsKey: String { Environment.isDebug ? testPurchaseRecordsKey : productionPurchaseRecordsKey }
        static let pushTokenKey = "yalovy.b.pushToken"
        // 【新项目必核对】【历史数据】设备身份跨环境保持一致，优先使用实际 Bundle ID。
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
