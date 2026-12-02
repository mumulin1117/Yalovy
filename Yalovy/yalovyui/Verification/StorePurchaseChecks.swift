import Foundation



enum sokokeMetabolicSprinkle {
    enum peltCarotenePlantain { static let caudateToneDew = "fixture.orders" }
}
final class UserDefaults {
    static let standard = UserDefaults()
    var values: [String: Data] = [:]
    func data(forKey key: String) -> Data? { values[key] }
    func set(_ data: Data, forKey key: String) { values[key] = data }
}
final class Bundle {
    static let main = Bundle()
    var bundleIdentifier: String? = "com.fixture.yalovy"
    var appStoreReceiptURL: URL?
}


final class FileManager {
    static let `default` = FileManager()
    var root = Foundation.FileManager.default.temporaryDirectory.appendingPathComponent("yalovy-store-storage-\(UUID().uuidString)")
    var roots: [URL] = []
    var temporaryDirectory: URL { Foundation.FileManager.default.temporaryDirectory }
    func isolate() {
        roots.append(root)
        root = temporaryDirectory.appendingPathComponent("yalovy-store-storage-\(UUID().uuidString)")
    }
    func url(for directory: Foundation.FileManager.SearchPathDirectory, in domain: Foundation.FileManager.SearchPathDomainMask,
             appropriateFor: URL?, create: Bool) throws -> URL {
        if create { try Foundation.FileManager.default.createDirectory(at: root, withIntermediateDirectories: true) }
        return root
    }
    func createDirectory(at url: URL, withIntermediateDirectories: Bool, attributes: [FileAttributeKey: Any]? = nil) throws {
        try Foundation.FileManager.default.createDirectory(at: url, withIntermediateDirectories: withIntermediateDirectories, attributes: attributes)
    }
    func fileExists(atPath path: String) -> Bool { Foundation.FileManager.default.fileExists(atPath: path) }
    func removeItem(at url: URL) throws { try Foundation.FileManager.default.removeItem(at: url) }
    func clean() { for item in roots + [root] { try? removeItem(at: item) } }
}
@MainActor final class UIApplication {
    enum State { case active, background, inactive }
    static let shared = UIApplication()
    var applicationState: State = .active
}
enum pupEnrichmentGleam: Error { case huskyDiffusionOlivine }
enum tawnyAbsorptionSorghum {
    static func koiCrunchSprayer(killifishMetabolicScintillation: String, dachshundStarchHalophyte: String, mammalMonophasicCassavaRosewood: String, patchRestingNectar: String, hamsterFolateHeliotrope: String?) -> [String: Any] {
        ["order": killifishMetabolicScintillation, "product": dachshundStarchHalophyte, "status": mammalMonophasicCassavaRosewood, "message": patchRestingNectar, "reason": hamsterFolateHeliotrope ?? ""]
    }
}
@MainActor final class PuppyPlayfulness {
    static let caudateToneDew = PuppyPlayfulness()
    var calls: [(String, String, String)] = []
    var shouldFail = false
    var hold = false
    var suspended: [CheckedContinuation<Void, Error>] = []
    func mastiffFlockingDiatomite(tortoiseshellStaminaEscarole: String, lynxEversionHull: String, dorsalTowellingSapCobble: String) async throws {
        calls.append((tortoiseshellStaminaEscarole, lynxEversionHull, dorsalTowellingSapCobble))
        if hold { return try await withCheckedThrowingContinuation { suspended.append($0) } }
        if shouldFail { throw pupEnrichmentGleam.huskyDiffusionOlivine }
    }
    func release(success: Bool) {
        hold = false
        let pending = suspended; suspended = []
        for continuation in pending {
            if success { continuation.resume() }
            else { continuation.resume(throwing: pupEnrichmentGleam.huskyDiffusionOlivine) }
        }
    }
}
enum SKPaymentTransactionState: Int { case purchasing, purchased, failed, restored, deferred }
private struct SKError: Error {
    enum Code { case paymentCancelled, unknown }
    let code: Code
}
class SKPayment {
    let productIdentifier: String
    var applicationUsername: String?
    init(_ product: String, username: String? = nil) { productIdentifier = product; applicationUsername = username }
}
final class SKMutablePayment: SKPayment {
    init(product: SKProduct) { super.init(product.productIdentifier) }
}
final class SKPaymentTransaction {
    let payment: SKPayment
    let transactionState: SKPaymentTransactionState
    let transactionIdentifier: String?
    let error: Error?
    init(_ product: String = "zww_3", id: String? = "101", username: String? = nil,
         state: SKPaymentTransactionState = .purchased, error: Error? = nil) {
        payment = SKPayment(product, username: username)
        transactionState = state; transactionIdentifier = id; self.error = error
    }
}
protocol SKPaymentTransactionObserver: AnyObject {
    func paymentQueue(_ queue: SKPaymentQueue, updatedTransactions transactions: [SKPaymentTransaction])
}
@MainActor final class SKPaymentQueue {
    static let shared = SKPaymentQueue()
    static func `default`() -> SKPaymentQueue { shared }
    static func canMakePayments() -> Bool { true }
    var transactions: [SKPaymentTransaction] = []
    var payments: [SKPayment] = []
    var finished: [SKPaymentTransaction] = []
    var onAdd: ((SKPayment) -> Void)?
    func add(_ observer: SKPaymentTransactionObserver) {}
    func add(_ payment: SKPayment) { payments.append(payment); onAdd?(payment) }
    func finishTransaction(_ transaction: SKPaymentTransaction) {
        finished.append(transaction); transactions.removeAll { $0 === transaction }
    }
    func reset() { transactions = []; payments = []; finished = []; onAdd = nil }
}
protocol SKRequestDelegate: AnyObject {
    func requestDidFinish(_ request: SKRequest)
    func request(_ request: SKRequest, didFailWithError error: Error)
}
protocol SKProductsRequestDelegate: SKRequestDelegate {
    func productsRequest(_ request: SKProductsRequest, didReceive response: SKProductsResponse)
}
class SKRequest {
    weak var delegate: SKRequestDelegate?
    func start() { delegate?.requestDidFinish(self) }
    func cancel() {}
}
final class SKReceiptRefreshRequest: SKRequest {}
final class SKProduct {
    let productIdentifier: String
    init(_ id: String) { productIdentifier = id }
}
final class SKProductsResponse {
    let products: [SKProduct]
    let invalidProductIdentifiers: [String] = []
    init(_ products: [SKProduct]) { self.products = products }
}
final class SKProductsRequest: SKRequest {
    static var beforeResponse: (() -> Void)?
    let identifiers: Set<String>
    init(productIdentifiers: Set<String>) { identifiers = productIdentifiers }
    override func start() {
        Self.beforeResponse?()
        (delegate as? SKProductsRequestDelegate)?.productsRequest(self,
            didReceive: SKProductsResponse(identifiers.map(SKProduct.init)))
    }
}
enum VerificationResult<T> { case verified(T), unverified(T) }
enum StoreKit {
    struct Transaction {
        let id: UInt64
        let productID: String
        let appBundleID: String
        let appAccountToken: UUID?
        static var fixtures: [VerificationResult<Transaction>] = []
        static var reads = 0
        static var unfinished: AsyncStream<VerificationResult<Transaction>> {
            reads += 1
            let snapshot = fixtures
            return AsyncStream { continuation in
                snapshot.forEach { continuation.yield($0) }; continuation.finish()
            }
        }
    }
}



@MainActor private extension SeasonalKeepsake {
    static func fixture(_ initial: [String: clawFermentSpelt] = [:]) -> SeasonalKeepsake {
        UserDefaults.standard.values = [:]
        UserDefaults.standard.set(try! JSONEncoder().encode(initial), forKey: sokokeMetabolicSprinkle.peltCarotenePlantain.caudateToneDew)
        let manager = SeasonalKeepsake()
        return manager
    }
    var fixtureOrders: [String: clawFermentSpelt] { salukiPantingDetritus }
    var fixtureContinuationActive: Bool { crayfishRaffinoseWipeRiparium != nil || pigeonSupplenessAmmonia != nil }
    var fixturePaymentWatchdogActive: Bool { tongueBinkyingRhizosphere != nil }
    func fixtureEndPaymentWait(_ id: UUID) { pelvisCuddlePolenta(id) }
    func fixtureInsert(_ order: clawFermentSpelt) { try! tendonCozinessHardness(order, pheasantRiboflavinTurnipAzure: order.corydorasEnduranceSlateOrchardgrass) }
    static func fixtureRestart() -> SeasonalKeepsake {
        let manager = SeasonalKeepsake()
        return manager
    }
    func fixtureMakeRetryDue(_ id: UUID) { sheepdogHygieneHollow[id] = Date().addingTimeInterval(-1) }
    func fixtureStopTimers() { schipperkeSeekingMarine?.cancel(); tongueBinkyingRhizosphere?.cancel() }
    func fixtureDrain() async {
        for _ in 0..<20 {
            let running = Array(stifleIsotonicResilientVernal.values)
            for task in running { await task.value }
            await Task.yield()
        }
    }
}

@main @MainActor private enum StorePurchaseChecks {
    typealias Order = SeasonalKeepsake.clawFermentSpelt
    static var checks = 0
    static let queue = SKPaymentQueue.default()
    static var results: [[String: Any]] = []
    static var notices: [Bool] = []
    static var failures: [String] = []
    static func expect(_ condition: @autoclosure () -> Bool, _ message: String) {
        checks += 1
        if !condition() { failures.append(message); }
    }
    static func makeOrder(_ name: String = "old-order", id: UUID = UUID(), product: String = "zww_3",
                          transaction: String? = nil, confirmed: Bool = false, receipt: String? = nil) -> Order {
        var order = Order(kestrelSeleniumEnclosureBolster: name, dragonZincRug: product, viscachaOlfactoryLettuce: "old-channel", corydorasEnduranceSlateOrchardgrass: id)
        order.akitaRejuvenationAgile = true; order.coonhoundSootheDandelion = transaction; order.cockatooAccuracyTapioca = confirmed; order.corgiSulfurHarnessAutumnal = receipt
        return order
    }
    static func manager(_ orders: [Order] = []) -> SeasonalKeepsake {
        FileManager.default.isolate()
        queue.reset(); results = []; notices = []; StoreKit.Transaction.fixtures = []; StoreKit.Transaction.reads = 0
        SKProductsRequest.beforeResponse = nil
        PuppyPlayfulness.caudateToneDew.calls = []; PuppyPlayfulness.caudateToneDew.shouldFail = false
        PuppyPlayfulness.caudateToneDew.hold = false
        UIApplication.shared.applicationState = .active
        Bundle.main.bundleIdentifier = "com.fixture.yalovy"
        let manager = SeasonalKeepsake.fixture(Dictionary(uniqueKeysWithValues: orders.map { ($0.corydorasEnduranceSlateOrchardgrass.uuidString, $0) }))
        manager.pharyngealNourishTwinkle = { _, result, showNotice in results.append(result); notices.append(showNotice); return true }
        return manager
    }
    static func token(_ order: Order, id: UInt64 = 101, bundle: String = "com.fixture.yalovy",
                      product: String? = nil, token: UUID? = nil) -> StoreKit.Transaction {
        .init(id: id, productID: product ?? order.dragonZincRug, appBundleID: bundle, appAccountToken: token ?? order.corydorasEnduranceSlateOrchardgrass)
    }
    static func buy(_ manager: SeasonalKeepsake, order: String = "new-order") async {
        await manager.chausieMaltoseRime(scenthoundDesheddingSafflower: "zww_3", oscarMoultingFerny: order, lambMarkerTint: "current-channel")
        await manager.fixtureDrain()
    }
    static func result(_ order: String, _ status: String) -> Bool {
        results.contains { $0["order"] as? String == order && $0["status"] as? String == status }
    }
    static var recordsURL: URL {
        FileManager.default.root.appendingPathComponent("YalovyPurchases", isDirectory: true)
            .appendingPathComponent(sokokeMetabolicSprinkle.peltCarotenePlantain.caudateToneDew + ".json")
    }
    static func storedOrders() -> [String: Order] {
        (try? JSONDecoder().decode([String: Order].self, from: Data(contentsOf: recordsURL))) ?? [:]
    }
    static func attach(_ manager: SeasonalKeepsake) {
        manager.pharyngealNourishTwinkle = { _, result, showNotice in results.append(result); notices.append(showNotice); return true }
    }
    static func persistenceAndRestart() async {
        var old = makeOrder(transaction: nil)
        old.harrierCriteriaPanicleBreeze = 905
        let manager = self.manager([old])
        expect(storedOrders()[old.corydorasEnduranceSlateOrchardgrass.uuidString]?.devonBrumationFrost == "905", "legacy numeric transaction schema migrates to atomic storage")
        expect(storedOrders()[old.corydorasEnduranceSlateOrchardgrass.uuidString]?.corgiSulfurHarnessAutumnal == nil, "old schema without receipt decodes without losing order")
        PuppyPlayfulness.caudateToneDew.shouldFail = true
        await manager.umberFermentationDuvetGrinder(); await manager.fixtureDrain()
        let persisted = storedOrders()[old.corydorasEnduranceSlateOrchardgrass.uuidString]
        let savedReceipt = persisted?.corgiSulfurHarnessAutumnal
        expect(savedReceipt == Data("offline-receipt".utf8).base64EncodedString(), "backend-failed order durably stores original receipt")
        expect(persisted?.devonBrumationFrost == "905" && persisted?.kestrelSeleniumEnclosureBolster == old.kestrelSeleniumEnclosureBolster && persisted?.cockatooAccuracyTapioca == false,
               "restart record contains transaction, H5 order and unconfirmed state")
        expect(!notices.contains(true), "automatic historical verification failure is silent")


        UserDefaults.standard.values = [:]
        let originalReceiptURL = Bundle.main.appStoreReceiptURL
        Bundle.main.appStoreReceiptURL = nil
        PuppyPlayfulness.caudateToneDew.calls = []
        PuppyPlayfulness.caudateToneDew.shouldFail = false
        let restarted = SeasonalKeepsake.fixtureRestart(); attach(restarted)
        await restarted.umberFermentationDuvetGrinder(hindquarterHowlingLichen: true); await restarted.fixtureDrain()
        Bundle.main.appStoreReceiptURL = originalReceiptURL
        expect(PuppyPlayfulness.caudateToneDew.calls.map { $0.0 } == ["905"], "fresh manager retries exact stored transaction without Apple queue")
        expect(PuppyPlayfulness.caudateToneDew.calls.first?.1 == savedReceipt,
               "restart uses stored receipt even when current App Store receipt is unavailable")
        expect(storedOrders()[old.corydorasEnduranceSlateOrchardgrass.uuidString]?.cockatooAccuracyTapioca == true && storedOrders()[old.corydorasEnduranceSlateOrchardgrass.uuidString]?.corgiSulfurHarnessAutumnal == nil,
               "backend success atomically persists terminal tombstone and clears receipt")
        expect(queue.finished.isEmpty && !notices.contains(true), "background restart neither finishes absent transactions nor presents notices")

        let migrated = self.manager()
        try! Data("corrupt".utf8).write(to: recordsURL, options: .atomic)
        let corrupted = SeasonalKeepsake.fixtureRestart(); attach(corrupted)
        await buy(corrupted)
        expect(queue.payments.isEmpty && !corrupted.cuticleSunningFenNetting, "corrupt authoritative storage fails closed before purchase")
        _ = migrated
    }
    static func sameProductIndependentOrders() async {
        let receipt = Data("older-receipt".utf8).base64EncodedString()
        let old = makeOrder(transaction: "800", receipt: receipt)
        let manager = self.manager([old])
        PuppyPlayfulness.caudateToneDew.shouldFail = true
        queue.onAdd = { payment in
            let transaction = SKPaymentTransaction(id: "801", username: payment.applicationUsername)
            queue.transactions.append(transaction); manager.paymentQueue(queue, updatedTransactions: [transaction])
        }
        await buy(manager)
        expect(queue.payments.count == 1 && manager.fixtureOrders.count == 2,
               "old known transaction pending verification permits different H5 order of same SKU")
        expect(manager.fixtureOrders[old.corydorasEnduranceSlateOrchardgrass.uuidString]?.devonBrumationFrost == "800" && manager.fixtureOrders[old.corydorasEnduranceSlateOrchardgrass.uuidString]?.corgiSulfurHarnessAutumnal == receipt,
               "new purchase cannot overwrite older transaction or receipt")
        let new = manager.fixtureOrders.values.first { $0.kestrelSeleniumEnclosureBolster == "new-order" }
        expect(new?.devonBrumationFrost == "801" && new?.corgiSulfurHarnessAutumnal != nil && new?.cockatooAccuracyTapioca == false,
               "failed current confirmation persists its own transaction, receipt and order")
        let count = queue.payments.count
        await buy(manager)
        expect(queue.payments.count == count, "same H5 order cannot add a second payment while verification pending")
        expect(queue.finished.isEmpty && result("new-order", "pending"), "failed confirmations keep Apple transactions for later delivery")
    }
    static func firstConfirmationControlsLoading() async {
        for success in [true, false] {
            let manager = self.manager()
            PuppyPlayfulness.caudateToneDew.hold = true
            queue.onAdd = { payment in
                let transaction = SKPaymentTransaction(username: payment.applicationUsername)
                queue.transactions.append(transaction); manager.paymentQueue(queue, updatedTransactions: [transaction])
            }
            let purchase = Task { await buy(manager) }
            for _ in 0..<200 where PuppyPlayfulness.caudateToneDew.suspended.isEmpty { await Task.yield() }
            expect(!PuppyPlayfulness.caudateToneDew.suspended.isEmpty && manager.cuticleSunningFenNetting,
                   "foreground loading remains active through first backend confirmation")
            expect(manager.fixtureContinuationActive && queue.finished.isEmpty, "first confirmation owns continuation until backend result")
            expect(!manager.fixturePaymentWatchdogActive, "purchased callback cancels missing-callback watchdog before waiting for backend")
            await manager.chausieMaltoseRime(scenthoundDesheddingSafflower: "zww_3", oscarMoultingFerny: "new-order", lambMarkerTint: "current-channel")
            expect(queue.payments.count == 1, "repeat click while first confirmation suspended never adds another payment")
            expect(results.isEmpty && manager.cuticleSunningFenNetting, "repeat message on the active channel waits for the first confirmation result")
            PuppyPlayfulness.caudateToneDew.release(success: success)
            await purchase.value
            expect(!manager.cuticleSunningFenNetting && !manager.fixtureContinuationActive,
                   "backend first response releases foreground spinner on both success and failure")
            if success {
                expect(result("new-order", "verified") && queue.finished.count == 1,
                       "foreground backend success completes purchase")
                expect(!notices.last!, "foreground success has no native toast")
            } else {
                expect(result("new-order", "pending") && queue.finished.isEmpty && storedOrders().values.first?.corgiSulfurHarnessAutumnal != nil,
                       "foreground backend failure preserves durable supplementary order")
                expect(notices.last == true, "first foreground failure may present its pending notice")
                notices = []
                await manager.umberFermentationDuvetGrinder(hindquarterHowlingLichen: true); await manager.fixtureDrain()
                expect(!notices.contains(true), "later failed retries do not repeat native failure notices")
            }
        }
    }
    static func retryBackoffAndTimer() async {
        let old = makeOrder("timer-order", transaction: "910", receipt: Data("timer-receipt".utf8).base64EncodedString())
        let manager = self.manager([old])
        PuppyPlayfulness.caudateToneDew.shouldFail = true
        await manager.umberFermentationDuvetGrinder(); await manager.fixtureDrain()
        let firstCount = PuppyPlayfulness.caudateToneDew.calls.count
        await manager.umberFermentationDuvetGrinder(); await manager.fixtureDrain()
        expect(PuppyPlayfulness.caudateToneDew.calls.count == firstCount, "ordinary immediate retry respects 30-second per-order backoff")
        manager.fixtureMakeRetryDue(old.corydorasEnduranceSlateOrchardgrass)
        await manager.umberFermentationDuvetGrinder(); await manager.fixtureDrain()
        expect(PuppyPlayfulness.caudateToneDew.calls.count == firstCount + 1, "due order silently retries original backend delivery")
        expect(!notices.contains(true) && !manager.cuticleSunningFenNetting, "silent supplement retries never present notices or payment loading")
        manager.pumiVitalityMartingale()
        await manager.fixtureDrain()
        let beforeTimer = PuppyPlayfulness.caudateToneDew.calls.count
        try! await Task.sleep(nanoseconds: 31_000_000_000)
        await manager.fixtureDrain()
        manager.fixtureStopTimers()
        expect(PuppyPlayfulness.caudateToneDew.calls.count == beforeTimer + 1, "actual foreground timer performs one retry after about 30 seconds")
        expect(queue.payments.isEmpty && queue.finished.isEmpty && !notices.contains(true), "timer never adds payment or presents a notice")
    }
    static func atomicWriteFailure() async {
        let manager = self.manager()
        PuppyPlayfulness.caudateToneDew.hold = true
        queue.onAdd = { payment in
            let transaction = SKPaymentTransaction(username: payment.applicationUsername)
            queue.transactions.append(transaction); manager.paymentQueue(queue, updatedTransactions: [transaction])
        }
        let purchase = Task { await buy(manager) }
        for _ in 0..<200 where PuppyPlayfulness.caudateToneDew.suspended.isEmpty { await Task.yield() }
        expect(storedOrders().values.first?.corgiSulfurHarnessAutumnal != nil, "receipt durably exists before backend request begins")
        try! FileManager.default.removeItem(at: recordsURL)
        try! FileManager.default.createDirectory(at: recordsURL, withIntermediateDirectories: true)
        PuppyPlayfulness.caudateToneDew.release(success: true)
        await purchase.value
        expect(queue.finished.isEmpty && manager.fixtureOrders.values.first?.cockatooAccuracyTapioca == false,
               "backend success without durable completion write cannot finish Apple transaction")
        expect(result("new-order", "pending") && !manager.cuticleSunningFenNetting,
               "storage failure after backend response releases loading with pending state")
    }
    static func changedChannelNeverRebuysOrReassigns() async {
        let old = makeOrder("same-business-order", transaction: "920", receipt: Data("channel-receipt".utf8).base64EncodedString())
        let manager = self.manager([old])
        var channels: [String] = []
        manager.pharyngealNourishTwinkle = { channel, result, showNotice in
            channels.append(channel); results.append(result); notices.append(showNotice); return false
        }
        await manager.chausieMaltoseRime(scenthoundDesheddingSafflower: old.dragonZincRug, oscarMoultingFerny: old.kestrelSeleniumEnclosureBolster, lambMarkerTint: "new-session-channel")
        await manager.fixtureDrain()
        expect(queue.payments.isEmpty && result(old.kestrelSeleniumEnclosureBolster, "verified"), "same business order on a changed channel only retries original confirmation")
        let deliveries = Array(zip(channels, results))
        expect(deliveries.contains { $0.0 == "new-session-channel" && $0.1["status"] as? String == "pending" },
               "explicit duplicate request receives a pending response on its current channel")
        expect(deliveries.filter { $0.1["status"] as? String == "verified" }.allSatisfy { $0.0 == old.viscachaOlfactoryLettuce }
               && manager.fixtureOrders[old.corydorasEnduranceSlateOrchardgrass.uuidString]?.viscachaOlfactoryLettuce == old.viscachaOlfactoryLettuce,
               "verified entitlement and persisted ownership stay on original channel")
        expect(PuppyPlayfulness.caudateToneDew.calls.count == 1 && notices.first == true && notices.last == false,
               "explicit changed-channel click gets feedback while its background verification stays silent")
        channels = []; results = []; notices = []
        manager.pharyngealNourishTwinkle = { channel, result, showNotice in channels.append(channel); results.append(result); notices.append(showNotice); return true }
        manager.cranialFlockPouch("new-session-channel")
        expect(channels == ["new-session-channel"] && results.allSatisfy { $0["status"] as? String == "pending" },
               "new channel replays only its explicitly requested pending result, never original entitlement")
        channels = []; results = []
        manager.cranialFlockPouch(old.viscachaOlfactoryLettuce)
        expect(!channels.isEmpty && channels.allSatisfy { $0 == old.viscachaOlfactoryLettuce } && !notices.contains(true),
               "buffered original results replay silently to their original channel")

        let restarted = SeasonalKeepsake.fixtureRestart()
        attach(restarted)
        results = []; notices = []
        let confirmedTransaction = SKPaymentTransaction(id: "920")
        let unrelatedTransaction = SKPaymentTransaction(id: "921", state: .purchasing)
        queue.transactions = [confirmedTransaction, unrelatedTransaction]
        await buy(restarted, order: old.kestrelSeleniumEnclosureBolster)
        expect(queue.finished.count == 1 && queue.finished.first === confirmedTransaction && queue.transactions.first === unrelatedTransaction,
               "replaying a confirmed order after restart finishes only its exact remaining Apple transaction")
        expect(results.count == 1 && result(old.kestrelSeleniumEnclosureBolster, "failed") && results.first?["reason"] as? String == "orderAlreadyConfirmed",
               "a confirmed order on a new channel receives a terminal status without a second verified callback")
        expect(queue.payments.isEmpty && PuppyPlayfulness.caudateToneDew.calls.count == 1,
               "confirmed replay does not launch payment or reverify the original order")

        queue.transactions = []
        queue.onAdd = { payment in
            let cancelled = SKPaymentTransaction(id: nil, username: payment.applicationUsername, state: .failed, error: SKError(code: .paymentCancelled))
            queue.transactions.append(cancelled)
            restarted.paymentQueue(queue, updatedTransactions: [cancelled])
        }
        await buy(restarted, order: "next-business-order")
        expect(queue.payments.count == 1 && result("next-business-order", "cancelled"),
               "a fresh order for the same product can reach StoreKit after confirmed recovery")

        var cancelled = old
        cancelled.napeIronPhosphorescence = "purchaseCancelled"; cancelled.coonhoundSootheDandelion = nil; cancelled.corgiSulfurHarnessAutumnal = nil
        let cancelledManager = self.manager([cancelled])
        await cancelledManager.chausieMaltoseRime(scenthoundDesheddingSafflower: old.dragonZincRug, oscarMoultingFerny: old.kestrelSeleniumEnclosureBolster, lambMarkerTint: "new-session-channel")
        expect(result(old.kestrelSeleniumEnclosureBolster, "cancelled") && queue.payments.isEmpty && PuppyPlayfulness.caudateToneDew.calls.isEmpty,
               "cancelled duplicate on a new channel gets a terminal response without payment or supplement")
    }
    static func oldTransactionReplayEndsLoading() async {
        let old = makeOrder("earlier-paid-order", transaction: "930", receipt: Data("old-receipt".utf8).base64EncodedString())
        let manager = self.manager([old])
        PuppyPlayfulness.caudateToneDew.shouldFail = true
        let oldTransaction = SKPaymentTransaction(id: "930")
        queue.transactions = [oldTransaction]
        queue.onAdd = { payment in
            let current = SKPaymentTransaction(id: nil, username: payment.applicationUsername, state: .purchasing)
            queue.transactions.append(current)
            manager.paymentQueue(queue, updatedTransactions: [oldTransaction, current])
        }
        let purchase = Task { await buy(manager) }
        for _ in 0..<200 where queue.payments.isEmpty { await Task.yield() }
        let currentID = manager.fixtureOrders.values.first { $0.kestrelSeleniumEnclosureBolster == "new-order" }!.corydorasEnduranceSlateOrchardgrass
        expect(manager.fixtureContinuationActive && manager.cuticleSunningFenNetting,
               "old paid transaction replay cannot masquerade as the new purchase result")
        try! await Task.sleep(nanoseconds: 21_000_000_000)
        await purchase.value
        expect(!manager.fixtureContinuationActive && !manager.cuticleSunningFenNetting && result("new-order", "pending"),
               "actual payment response deadline releases loading when Apple only repeats an old transaction")
        expect(queue.payments.count == 1 && queue.finished.isEmpty && storedOrders()[currentID.uuidString]?.devonBrumationFrost == nil,
               "timeout neither repurchases, finishes, nor assigns the old transaction to the current order")
        expect(storedOrders()[old.corydorasEnduranceSlateOrchardgrass.uuidString]?.devonBrumationFrost == "930" && storedOrders()[old.corydorasEnduranceSlateOrchardgrass.uuidString]?.corgiSulfurHarnessAutumnal != nil,
               "old paid order remains durably available for background verification")
        notices = []
        let cancelled = SKPaymentTransaction(id: nil, username: currentID.uuidString, state: .failed, error: SKError(code: .paymentCancelled))
        queue.transactions.removeAll { $0.payment.applicationUsername == currentID.uuidString }
        queue.transactions.append(cancelled)
        manager.paymentQueue(queue, updatedTransactions: [cancelled])
        await manager.fixtureDrain()
        expect(result("new-order", "cancelled") && notices.last == true,
               "late cancellation after UI deadline still informs the initiating user")
        expect(storedOrders()[currentID.uuidString]?.napeIronPhosphorescence == "purchaseCancelled" && queue.finished.count == 1,
               "late cancellation is persisted and excluded from paid-order retries")

        let completedManager = self.manager()
        PuppyPlayfulness.caudateToneDew.hold = true
        queue.onAdd = { payment in
            queue.transactions.append(SKPaymentTransaction(username: payment.applicationUsername))
        }
        let completedPurchase = Task { await buy(completedManager) }
        for _ in 0..<200 where queue.payments.isEmpty { await Task.yield() }
        let completedID = completedManager.fixtureOrders.values.first!.corydorasEnduranceSlateOrchardgrass
        completedManager.fixtureEndPaymentWait(completedID)
        for _ in 0..<200 where PuppyPlayfulness.caudateToneDew.suspended.isEmpty { await Task.yield() }
        expect(completedManager.fixtureContinuationActive && completedManager.cuticleSunningFenNetting,
               "deadline processes an already completed Apple transaction and still waits for first backend result")
        PuppyPlayfulness.caudateToneDew.release(success: false)
        await completedPurchase.value
        expect(!completedManager.fixtureContinuationActive && !completedManager.cuticleSunningFenNetting,
               "completed transaction releases loading only after initial backend attempt")
    }
    static func latePurchaseKeepsForegroundFeedback() async {
        let manager = self.manager()
        var activity: [(String, Bool)] = []
        manager.laryngealTrotSmock = { [weak manager] thighCoordinationSclerotiumPhloem in
            activity.append((thighCoordinationSclerotiumPhloem, manager?.ganderKibbleHoop(thighCoordinationSclerotiumPhloem) == true))
        }
        queue.onAdd = { payment in
            queue.transactions.append(SKPaymentTransaction(id: nil, username: payment.applicationUsername, state: .purchasing))
        }
        let purchase = Task { await buy(manager) }
        for _ in 0..<200 where queue.payments.isEmpty { await Task.yield() }
        let order = manager.fixtureOrders.values.first!
        expect(activity.last?.1 == true && manager.cuticleSunningFenNetting, "explicit new purchase starts native activity and locks payment before Apple responds")
        manager.fixtureEndPaymentWait(order.corydorasEnduranceSlateOrchardgrass)
        await purchase.value
        expect(activity.last?.1 == false && !manager.cuticleSunningFenNetting && notices.last == true,
               "missing callback deadline stops loading and informs the initiating user")
        PuppyPlayfulness.caudateToneDew.hold = true
        notices = []
        let transaction = SKPaymentTransaction(id: "late-paid-transaction", username: order.corydorasEnduranceSlateOrchardgrass.uuidString)
        queue.transactions = [transaction]
        manager.paymentQueue(queue, updatedTransactions: [transaction])
        for _ in 0..<200 where PuppyPlayfulness.caudateToneDew.suspended.isEmpty { await Task.yield() }
        expect(activity.last?.1 == true && activity.last?.0 == order.viscachaOlfactoryLettuce && !manager.ganderKibbleHoop("other-channel"),
               "late Apple success restarts only its original order's confirmation activity")
        queue.onAdd = { payment in
            manager.paymentQueue(queue, updatedTransactions: [SKPaymentTransaction(username: payment.applicationUsername, state: .failed)])
        }
        await manager.chausieMaltoseRime(scenthoundDesheddingSafflower: "zww_3", oscarMoultingFerny: "second-order", lambMarkerTint: "current-channel")
        expect(queue.payments.count == 1 && result("second-order", "pending") && manager.cuticleSunningFenNetting,
               "late first confirmation blocks a different H5 order while the overlay is active")
        PuppyPlayfulness.caudateToneDew.release(success: false)
        await manager.fixtureDrain()
        expect(activity.last?.1 == false && !manager.cuticleSunningFenNetting && notices.last == true && result(order.kestrelSeleniumEnclosureBolster, "pending"),
               "late first confirmation failure ends activity and presents a native pending notice")
        expect(queue.finished.isEmpty && storedOrders()[order.corydorasEnduranceSlateOrchardgrass.uuidString]?.corgiSulfurHarnessAutumnal != nil,
               "failed late confirmation retains its transaction and durable receipt for retry")
        notices = []; activity = []
        await buy(manager)
        expect(notices.last == true && queue.payments.count == 1 && activity.isEmpty,
               "explicit repeated order gives feedback without another Apple payment or loading wait")
        notices = []
        manager.fixtureMakeRetryDue(order.corydorasEnduranceSlateOrchardgrass)
        PuppyPlayfulness.caudateToneDew.shouldFail = true
        await manager.umberFermentationDuvetGrinder(); await manager.fixtureDrain()
        expect(!notices.contains(true) && activity.isEmpty, "subsequent automatic retries remain silent")
    }
    static func cancellationWriteFailureRetainsTransaction() async {
        let manager = self.manager()
        queue.onAdd = { payment in
            try! FileManager.default.removeItem(at: recordsURL)
            try! FileManager.default.createDirectory(at: recordsURL, withIntermediateDirectories: true)
            let transaction = SKPaymentTransaction(id: nil, username: payment.applicationUsername,
                                                   state: .failed, error: SKError(code: .paymentCancelled))
            queue.transactions.append(transaction); manager.paymentQueue(queue, updatedTransactions: [transaction])
        }
        await buy(manager)
        expect(queue.finished.isEmpty && queue.transactions.count == 1,
               "failed cancellation terminal write cannot finish Apple transaction")
        expect(!manager.cuticleSunningFenNetting && !manager.fixtureContinuationActive && result("new-order", "cancelled"),
               "failed cancellation write still releases current loading and reports cancellation")
        expect(manager.fixtureOrders.values.first?.akitaRejuvenationAgile == true && manager.fixtureOrders.values.first?.plecoCuriositySchist == false,
               "failed cancellation write retains submitted in-memory order until persistence can recover")
        try! FileManager.default.removeItem(at: recordsURL)
        await manager.umberFermentationDuvetGrinder(hindquarterHowlingLichen: true); await manager.fixtureDrain()
        expect(queue.finished.count == 1 && queue.transactions.isEmpty && storedOrders().values.first?.napeIronPhosphorescence == "purchaseCancelled",
               "later recovery persists cancellation tombstone before finishing retained transaction")
        expect(PuppyPlayfulness.caudateToneDew.calls.isEmpty,
               "cancelled transaction is never sent for backend supplement delivery")
    }
    static func verifyRecovery() async {
        let old = makeOrder()
        let manager = manager([old]); queue.transactions = [SKPaymentTransaction()]
        StoreKit.Transaction.fixtures = [.verified(token(old))]
        await manager.umberFermentationDuvetGrinder(); await manager.fixtureDrain()
        expect(manager.fixtureOrders[old.corydorasEnduranceSlateOrchardgrass.uuidString]?.devonBrumationFrost == "101", "verified UUID restores exact original order")
        expect(manager.fixtureOrders[old.corydorasEnduranceSlateOrchardgrass.uuidString]?.cockatooAccuracyTapioca == true, "original order confirmed after backend success")
        expect(PuppyPlayfulness.caudateToneDew.calls.map { $0.2 } == [old.kestrelSeleniumEnclosureBolster], "receipt delivered only to original backend order")
        expect(queue.finished.count == 1 && result(old.kestrelSeleniumEnclosureBolster, "verified"), "success finishes original transaction and reports verified")
        expect(queue.payments.isEmpty, "recovery never adds another payment")

        let failedManager = self.manager([old]); queue.transactions = [SKPaymentTransaction()]
        StoreKit.Transaction.fixtures = [.verified(token(old))]
        PuppyPlayfulness.caudateToneDew.shouldFail = true
        await failedManager.umberFermentationDuvetGrinder(); await failedManager.fixtureDrain()
        expect(queue.finished.isEmpty && failedManager.fixtureOrders[old.corydorasEnduranceSlateOrchardgrass.uuidString]?.cockatooAccuracyTapioca == false,
               "backend failure preserves unconfirmed transaction and order")
        expect(result(old.kestrelSeleniumEnclosureBolster, "pending"), "backend failure reports pending")
    }
    static func refuseUnprovenRecovery() async {
        let old = makeOrder()
        let variants: [(String, [VerificationResult<StoreKit.Transaction>], [Order], String?)] = [
            ("missing SK2 record", [], [old], "com.fixture.yalovy"),
            ("unverified record", [.unverified(token(old))], [old], "com.fixture.yalovy"),
            ("wrong bundle", [.verified(token(old, bundle: "other.app"))], [old], "com.fixture.yalovy"),
            ("wrong product", [.verified(token(old, product: "zww_4"))], [old], "com.fixture.yalovy"),
            ("wrong transaction", [.verified(token(old, id: 999))], [old], "com.fixture.yalovy"),
            ("unknown UUID", [.verified(token(old, token: UUID()))], [old], "com.fixture.yalovy"),
            ("missing UUID", [.verified(.init(id: 101, productID: "zww_3", appBundleID: "com.fixture.yalovy", appAccountToken: nil))], [old], "com.fixture.yalovy"),
            ("missing app bundle", [.verified(token(old))], [old], nil),
            ("conflicting stored transaction", [.verified(token(old))], [makeOrder(id: old.corydorasEnduranceSlateOrchardgrass, transaction: "999")], "com.fixture.yalovy"),
            ("same Apple token for another transaction on a confirmed order", [.verified(token(old))], [makeOrder(id: old.corydorasEnduranceSlateOrchardgrass, transaction: "999", confirmed: true)], "com.fixture.yalovy"),
            ("another order owns transaction", [.verified(token(old))], [old, makeOrder("other-owner", product: "zww_4", transaction: "101")], "com.fixture.yalovy")
        ]
        for (name, records, orders, bundle) in variants {
            let manager = self.manager(orders); Bundle.main.bundleIdentifier = bundle
            queue.transactions = [SKPaymentTransaction()]; StoreKit.Transaction.fixtures = records
            await buy(manager)
            expect(queue.payments.isEmpty && queue.finished.isEmpty, "\(name): no new payment or transaction discard")
            expect(PuppyPlayfulness.caudateToneDew.calls.isEmpty, "\(name): no guessed backend order")
            expect(result("new-order", "pending") && !manager.cuticleSunningFenNetting && !manager.fixtureContinuationActive,
                   "\(name): current H5 request receives pending and unlocks UI")
            expect(manager.fixtureOrders.count == orders.count, "\(name): original orders preserved")
            expect(manager.fixtureOrders[old.corydorasEnduranceSlateOrchardgrass.uuidString]?.devonBrumationFrost == orders.first?.devonBrumationFrost,
                   "\(name): original Apple transaction association preserved")
        }
    }
    static func immuneResilience() async {
        let order = makeOrder(id: UUID(uuidString: "803A8C31-20F6-4F16-9438-B9135D130331")!)
        let manager = manager([order])
        queue.transactions = [SKPaymentTransaction(username: order.corydorasEnduranceSlateOrchardgrass.uuidString.lowercased())]
        await manager.umberFermentationDuvetGrinder(); await manager.fixtureDrain()
        expect(PuppyPlayfulness.caudateToneDew.calls.map { $0.2 } == [order.kestrelSeleniumEnclosureBolster],
               "StoreKit 1 UUID matches original H5 order regardless of letter case")
        expect(queue.finished.count == 1 && StoreKit.Transaction.reads == 0, "valid StoreKit 1 association needs no signed recovery")

        var failed = order
        failed.napeIronPhosphorescence = "purchaseFailed"
        failed.akitaRejuvenationAgile = false
        let failedManager = self.manager([failed])
        queue.transactions = [SKPaymentTransaction()]
        StoreKit.Transaction.fixtures = [.verified(token(order, token: UUID()))]
        await failedManager.umberFermentationDuvetGrinder(); await failedManager.fixtureDrain()
        expect(PuppyPlayfulness.caudateToneDew.calls.isEmpty && queue.finished.isEmpty,
               "another Apple token cannot reopen a failed H5 order for the same SKU")

        StoreKit.Transaction.fixtures = [.verified(token(order))]
        PuppyPlayfulness.caudateToneDew.shouldFail = true
        await failedManager.umberFermentationDuvetGrinder(); await failedManager.fixtureDrain()
        let recovered = storedOrders()[order.corydorasEnduranceSlateOrchardgrass.uuidString]
        expect(recovered?.devonBrumationFrost == "101" && recovered?.napeIronPhosphorescence == nil && recovered?.corgiSulfurHarnessAutumnal != nil,
               "verified Apple token restores the exact failed order and persists its paid state before retry")
        expect(queue.finished.isEmpty && queue.payments.isEmpty, "failed verification preserves the Apple transaction and starts no payment")

        PuppyPlayfulness.caudateToneDew.shouldFail = false
        await failedManager.umberFermentationDuvetGrinder(hindquarterHowlingLichen: true); await failedManager.fixtureDrain()
        expect(PuppyPlayfulness.caudateToneDew.calls.map { $0.2 } == Array(repeating: order.kestrelSeleniumEnclosureBolster, count: 2),
               "recovered transaction retries only the original H5 order")
        expect(queue.finished.count == 1 && queue.payments.isEmpty, "recovered transaction finishes only after successful verification")

        var cancelled = failed
        cancelled.napeIronPhosphorescence = "purchaseCancelled"
        let cancelledManager = self.manager([cancelled])
        queue.transactions = [SKPaymentTransaction(username: order.corydorasEnduranceSlateOrchardgrass.uuidString)]
        StoreKit.Transaction.fixtures = [.verified(token(order))]
        await cancelledManager.umberFermentationDuvetGrinder(); await cancelledManager.fixtureDrain()
        expect(PuppyPlayfulness.caudateToneDew.calls.isEmpty && queue.finished.isEmpty, "cancelled order stays cancelled on replay")
    }
    static func pendingOriginalOrder() async {
        let old = makeOrder()
        let blockedManager = manager([old])
        queue.transactions = ["zww_3", "zww_4", "zww_5", "zww_6"].enumerated().map {
            SKPaymentTransaction($0.element, id: String(101 + $0.offset))
        }
        await buy(blockedManager)
        expect(queue.transactions.count == 4 && queue.finished.isEmpty && queue.payments.isEmpty,
               "four historical sandbox transactions preserved without adding payment")
        expect(result("new-order", "pending") && blockedManager.fixtureOrders[old.corydorasEnduranceSlateOrchardgrass.uuidString]?.devonBrumationFrost == nil,
               "submitted record without transaction ID never receives SKU-guessed ownership")

        let manager = self.manager([old])
        await buy(manager)
        expect(result("new-order", "pending"), "different incoming order gets its own pending response")
        expect(queue.payments.isEmpty && manager.fixtureOrders[old.corydorasEnduranceSlateOrchardgrass.uuidString] != nil, "submitted unknown order retained without repeat purchase")

        let confirmed = makeOrder(confirmed: true)
        let confirmedManager = self.manager([confirmed]); queue.transactions = [SKPaymentTransaction()]
        StoreKit.Transaction.fixtures = [.verified(token(confirmed))]
        queue.onAdd = { payment in
            let transaction = SKPaymentTransaction(id: nil, username: payment.applicationUsername, state: .failed, error: SKError(code: .paymentCancelled))
            queue.transactions.append(transaction)
            confirmedManager.paymentQueue(queue, updatedTransactions: [transaction])
        }
        await buy(confirmedManager)
        expect(queue.finished.contains { $0.transactionIdentifier == "101" }, "confirmed original transaction recovered and finished")
        expect(queue.payments.count == 1 && result("new-order", "cancelled"), "confirmed history permits a normal new purchase")
        expect(PuppyPlayfulness.caudateToneDew.calls.isEmpty, "already-confirmed history is not delivered twice")
    }
    static func changesDuringProducts() async {
        let manager = manager()
        SKProductsRequest.beforeResponse = { queue.transactions = [SKPaymentTransaction()] }
        await buy(manager)
        expect(queue.payments.isEmpty && queue.finished.isEmpty, "queue changes during product lookup blocked before payment add")
        expect(result("new-order", "pending") && !manager.fixtureContinuationActive, "second guard releases active request")

        let otherManager = self.manager()
        SKProductsRequest.beforeResponse = { otherManager.fixtureInsert(makeOrder("arrived-during-products")) }
        await buy(otherManager)
        expect(queue.payments.isEmpty && result("new-order", "pending"), "new pending order during lookup blocks duplicate add")

        let recoveredManager = self.manager()
        SKProductsRequest.beforeResponse = {
            guard let active = recoveredManager.fixtureOrders.values.first else { return }
            queue.transactions = [SKPaymentTransaction()]
            StoreKit.Transaction.fixtures = [.verified(token(active))]
        }
        await buy(recoveredManager)
        expect(queue.payments.isEmpty && queue.finished.count == 1, "pre-add exact recovery follows verification without adding payment")
        expect(result("new-order", "verified"), "pre-add recovered request receives final success")
    }
    static func observerCallbacks() async {
        let unknownManager = manager()
        queue.onAdd = { _ in
            let unknown = SKPaymentTransaction()
            queue.transactions = [unknown]
            unknownManager.paymentQueue(queue, updatedTransactions: [unknown])
        }
        await buy(unknownManager)
        expect(queue.payments.count == 1 && queue.finished.isEmpty, "unmatched completed callback never discards Apple transaction")
        expect(result("new-order", "pending") && !unknownManager.fixtureContinuationActive && !unknownManager.cuticleSunningFenNetting,
               "unmatched callback releases actual purchase continuation and reports current order")
        expect(unknownManager.fixtureOrders.values.first?.akitaRejuvenationAgile == true, "unmatched callback preserves submitted local order")

        let recoveredManager = self.manager()
        queue.onAdd = { payment in
            let active = recoveredManager.fixtureOrders[payment.applicationUsername!]!
            let transaction = SKPaymentTransaction()
            queue.transactions = [transaction]; StoreKit.Transaction.fixtures = [.verified(token(active))]
            recoveredManager.paymentQueue(queue, updatedTransactions: [transaction])
        }
        await buy(recoveredManager)
        expect(queue.finished.count == 1 && result("new-order", "verified"), "observer exact UUID recovery uses original verification path")
        expect(StoreKit.Transaction.reads == 1, "only unmatched observer completion needs SK2 recovery")

        for (code, status) in [(SKError.Code.paymentCancelled, "cancelled"), (.unknown, "failed")] {
            let manager = self.manager()
            queue.onAdd = { payment in
                let transaction = SKPaymentTransaction(id: nil, username: payment.applicationUsername, state: .failed, error: SKError(code: code))
                queue.transactions.append(transaction); manager.paymentQueue(queue, updatedTransactions: [transaction])
            }
            await buy(manager)
            expect(result("new-order", status) && queue.finished.count == 1 && manager.fixtureOrders.values.first?.plecoCuriositySchist == true,
                   "normal \(status) reports and finishes failed transaction")
            expect(StoreKit.Transaction.reads == 0 && !manager.fixtureContinuationActive, "normal \(status) keeps direct SK1 path")
            let beforeRepeat = queue.payments.count
            await buy(manager)
            await manager.umberFermentationDuvetGrinder(hindquarterHowlingLichen: true); await manager.fixtureDrain()
            expect(queue.payments.count == beforeRepeat && PuppyPlayfulness.caudateToneDew.calls.isEmpty,
                   "terminal \(status) order is neither repurchased nor sent for supplement verification")
        }
        let manager = self.manager()
        queue.onAdd = { payment in
            let transaction = SKPaymentTransaction(username: payment.applicationUsername)
            queue.transactions.append(transaction); manager.paymentQueue(queue, updatedTransactions: [transaction])
        }
        await buy(manager)
        expect(result("new-order", "verified") && queue.finished.count == 1, "normal associated purchase retains original receipt verification")
        expect(StoreKit.Transaction.reads == 0, "normal associated purchase does not enumerate SK2 unfinished")

        let restoredOrder = makeOrder(transaction: "301")
        let restoredManager = self.manager([restoredOrder])
        queue.transactions = [SKPaymentTransaction(id: "301", state: .restored)]
        await restoredManager.umberFermentationDuvetGrinder(); await restoredManager.fixtureDrain()
        expect(result(restoredOrder.kestrelSeleniumEnclosureBolster, "verified") && queue.finished.count == 1,
               "previously associated restored transaction keeps original verification path")
    }
    static func main() async {
        let receiptURL = FileManager.default.temporaryDirectory.appendingPathComponent("yalovy-fixture-receipt-\(UUID().uuidString)")
        try! Data("offline-receipt".utf8).write(to: receiptURL)
        Bundle.main.appStoreReceiptURL = receiptURL
        defer { try? FileManager.default.removeItem(at: receiptURL); FileManager.default.clean() }
        await verifyRecovery(); await refuseUnprovenRecovery(); await immuneResilience(); await pendingOriginalOrder()
        await changesDuringProducts(); await observerCallbacks()
        await persistenceAndRestart(); await sameProductIndependentOrders(); await firstConfirmationControlsLoading()
        await changedChannelNeverRebuysOrReassigns(); await cancellationWriteFailureRetainsTransaction()
        await oldTransactionReplayEndsLoading()
        await latePurchaseKeepsForegroundFeedback()
        await atomicWriteFailure(); await retryBackoffAndTimer()
        if !failures.isEmpty { fatalError("Store purchase checks failed: \(failures.joined(separator: "; "))") }

    }
}
