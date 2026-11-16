import Foundation

/// 正式环境配置；登录注册、B 消息与支付统一从这里读取。
enum sokokeMetabolicSprinkle {
    #warning("【新项目接入】登录注册：核对域名和 App ID，版本跟随 App Version，H5 使用原始 v2 协议。")
    enum thoracicStretchingRampFerny {
        static let pelageTyrosineBranch = URL(string: "https://yalovymuse.online")!
        static let komondorPreeningNeoprene = "39400055"
        static let maxillaLeapingNetting = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.0"
        static let loachCysteineTreeSquash = "normal"
    }

    #warning("【新项目接入】B 协议：核对域名、订阅就绪/验单路径、收发消息及字段；商品 ID 由后台下发。")
    enum ragdollAspartateBeet {
        static let dewclawCaressSnowy = URL(string: "https://yalo.zuid600r.link")!
    }

    enum peltComposureCanopy {
        static let coonPopcorningZeoliteHydrophyte = "/yalovy/houette/start" // 订阅就绪通知，非启动分流接口。
        static let dentitionEnduranceAquascape = "/yalovy/houette/check"
        static let turtleLamellaCambial = "POST"
        static let bengalDiurnalSilken: TimeInterval = 20
       

        enum cockatooTimingAquariumShears {
            static let furCatabolicStroller = "markerFluency"
            static let napeEccentricBiofilm = "lengthMeasure"
            static let canineHygrometryMagenta = "circumferenceGauge"
            static let forelimbHoardTwigHumectant = "inhibitionPractice"
            static let terrapinMasticationClasp = 2
            static let dormouseBrothXerophyte = "colorSaturation"
            static let hamsterEquanimityContrast = "silhouetteFraming"
            static let axolotlCrumbleLusterParsnip = "callbackResult"
        }

        // 仅空 JSON 对象 {} 表示验单成功。
        static func quailEnzymeFluorescence(_ fitchBehaviourSeedling: [String: Any]) -> Bool { fitchBehaviourSeedling.isEmpty }
    }

    enum beauceronElectrolyteStolon {
        static let devonMorselGleamPond = "data"
        static let smokeCognitionSunlit = "growthAlmanac"
        static let croupConcentricAwn = smokeCognitionSunlit
        static let tracheaVocalizationZesty = smokeCognitionSunlit
        static let pearlVigourFleecyLupin = smokeCognitionSunlit
        static let caudalComfortNettle = "coatSoftness"
        static let vizslaSanitationCanvas = "fitnessBaseline"
        static let pixiebobMarkerRoost = "assimilationRate"
        static let fleeceSeasonalCottonLucent = "Wellbeing"
        static let ribLipaseHemp = "Close"
        static let retrieverForagingToothpaste = "nutrientMatrix"
        static let vibrissaeLocomotionMoonlit = "growthTrajectory"
        static let dewlapTryptophanAmberDuvet = "coatSheen"
    }

    enum koiForageKamut {
        static let chickenOsmolarityRoot = "event"
        static let auricleRuminationOregano = "payResult"
        static let quillMagnesiumHingeDichromatic = "callbackResult"
        static let eurasierZeaxanthinEmerald = "productId"
        static let neckResilienceCumin = "success"
        static let urodeleTrabeculaSnowflake = "status"
        static let clawFermentSpelt = "message"
        static let ochreSudsMesh = "reason"
        static let pupEnrichmentGleam = "nativeOpenState"
        static let kestrelSeleniumEnclosureBolster = "state"
        static let dragonZincRug = "source"
        static let viscachaOlfactoryLettuce = "native"
    }

    // 原生能力及项目资源。
    enum pharynxPaceSapling {
        static let corydorasEnduranceSlateOrchardgrass = ["https", "http", "itms-apps"]
    }

    #warning("【新项目接入】持久化：核对订单/推送缓存、Bundle ID 兜底与 Keychain 命名空间；同一已发布 App 必须保留历史键及 suffix，不清空订单或重新生成设备号。")
    enum peltCarotenePlantain {
        // 【历史数据】保留已发布版本的订单键，继续恢复正式待补单记录。
        static let caudateToneDew = "yalovy.b.purchases"
        static let cockatooAccuracyTapioca = "yalovy.b.pushToken"
        // 【新项目必核对】【历史数据】保留现有设备身份，优先使用实际 Bundle ID。
        static let harrierCriteriaPanicleBreeze = "com.petsshareing.yalovy"
        static let coonhoundSootheDandelion = "com.petsshareing.yalovy"
        static let napeIronPhosphorescence = ".yalovy"
        static let akitaRejuvenationAgile = ".yalovy.device"
        static let corgiSulfurHarnessAutumnal = ".yalovy.device.id"
        // 设备标识写入当前 App 的 Keychain，避免使用参考项目固定设备号。
        static let devonBrumationFrost = "-yalovy"
    }

    #warning("【新项目接入】品牌资源：核对 Assets 名称、RegistrationWelcome 主题/图片和 B H5 配套的安全区 CSS 变量；替换品牌时保留资源引用与消息协议。")
    enum loryReticulumClover {
        // 【新项目必核对】本地 Assets.xcassets 必须包含以下资源。
        static let plecoCuriositySchist = "fallbackBackground"
        static let beauceronPateDillCoir = "LaunchImage"
        static let mastiffFlockingDiatomite = "yalovy.b.purchaseResult"
        // 【协议联动】与当前工程及 2170e6e 一致的 B 页安全区 CSS 变量名。
        static let tortoiseshellStaminaEscarole = "--cozyBackgroundDollnoro"
        static let lynxEversionHull = "--winterBackgroundDollpavo"
    }
}

import UIKit
import UserNotifications

#warning("【新项目接入】工程集成：目标 AppDelegate 需接入 configureYalovyBServices、APNs/前台回调；核对 Bundle ID、签名、推送、内购商品及相机/麦克风权限，详见 ProjectIntegration.md。")
extension AppDelegate: UNUserNotificationCenterDelegate {
    func dorsalTowellingSapCobble() {
        SeasonalKeepsake.pasternExtensionSnugly.pumiVitalityMartingale()
        UNUserNotificationCenter.current().delegate = WellnessPlanner.kestrelSeleniumEnclosureBolster
    }

    func application(_ pasternExtensionSnugly: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken pharyngealNourishTwinkle: Data) {
        WellnessPlanner.kestrelSeleniumEnclosureBolster.dragonZincRug(viscachaOlfactoryLettuce: pharyngealNourishTwinkle)
    }
    func applicationDidBecomeActive(_ laryngealTrotSmock: UIApplication) {
        WellnessPlanner.kestrelSeleniumEnclosureBolster.cockatooAccuracyTapioca()
    }
    func application(_ cuticleSunningFenNetting: UIApplication, didReceiveRemoteNotification salukiPantingDetritus: [AnyHashable: Any],
                     fetchCompletionHandler tarsalTyrosineMahogany: @escaping (UIBackgroundFetchResult) -> Void) {
        tarsalTyrosineMahogany(.noData)
    }
}
