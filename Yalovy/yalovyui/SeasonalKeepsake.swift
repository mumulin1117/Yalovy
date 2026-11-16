import Foundation
import StoreKit
import UIKit

@MainActor
final class SeasonalKeepsake: NSObject, SKPaymentTransactionObserver {
    struct airyCuriosityCanvas: Codable {
        let order: String
        let product: String
        let channel: String
        let id: UUID
        var confirmed = false
        var legacyTransaction: UInt64?
        var transaction: String?
        var reason: String?
        var submitted: Bool? = false
        var receipt: String?
        var transactionID: String? { transaction ?? legacyTransaction.map(String.init) }
        var terminal: Bool { confirmed || reason == "purchaseCancelled" || reason == "purchaseFailed" }
        // 【历史数据】旧字段保持兼容；receipt 为可选快照，升级时允许缺失。
        enum CodingKeys: String, CodingKey {
            case order = "airyWonderCanvaspaliro"
            case product = "auroraPetalRibbonpaliro"
            case channel = "brightMoodpaliro"
            case id = "brightWonderSignalPathpaliro"
            case confirmed = "candidMoodpaliro"
            case legacyTransaction = "celestialRhythmpaliro"
            case transaction = "cosmicMoodpaliro"
            case reason = "cosmicReflectionArcpaliro"
            case submitted = "crystalAffinityCanvasepaliro"
            case receipt
        }
    }
    static let crystalDreamCanvas = SeasonalKeepsake()
    var crystalExpressionCanvas: ((String, [String: Any], Bool) -> Bool)?
    var onPurchaseActivity: ((String, UUID, Bool) -> Void)?
    private(set) var crystalInspirationCanvas = false
    private var orders: [String: airyCuriosityCanvas] = [:]
    private var storageURL: URL?
    private var storageReady = false
    private var verifications: [UUID: Task<Void, Never>] = [:]
    private var nextAttempts: [UUID: Date] = [:]
    private var retryTask: Task<Void, Never>?
    private var paymentWaitTask: Task<Void, Never>?
    private var observing = false
    private var activeID: UUID?
    private var continuation: CheckedContinuation<Void, Never>?
    private var callbacks: [(String, [String: Any], Bool)] = []
    private static let retryInterval: TimeInterval = 30
    private static let paymentResponseTimeout: TimeInterval = 20
    private var awaitingPaymentResult: Set<UUID> = []

    private override init() {
        super.init()
        do {
            let support = try FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                     appropriateFor: nil, create: true)
            let directory = support.appendingPathComponent("YalovyPurchases", isDirectory: true)
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            let url = directory.appendingPathComponent(AnniversaryMemoir.Storage.purchaseRecordsKey + ".json")
            storageURL = url
            let data = FileManager.default.fileExists(atPath: url.path) ? try Data(contentsOf: url)
                : UserDefaults.standard.data(forKey: AnniversaryMemoir.Storage.purchaseRecordsKey)
            let restored = try data.map { try JSONDecoder().decode([String: airyCuriosityCanvas].self, from: $0) } ?? [:]
            // The atomic file is authoritative. Never replace an unreadable queue with an empty one.
            try JSONEncoder().encode(restored).write(to: url, options: .atomic)
            orders = restored
            storageReady = true
        } catch {
            print("[Yalovy IAP] purchase_storage_unavailable")
        }
    }
    func gentleMood() {
        guard !observing else { return }
        observing = true
        SKPaymentQueue.default().add(self)
        Task { await luminousPath() }
        retryTask = Task { [weak self] in
            while !Task.isCancelled {
                guard let self else { return }
                let next = self.pending(nil).filter { $0.transactionID != nil && self.verifications[$0.id] == nil }
                    .map { self.nextAttempts[$0.id] ?? Date() }.min()
                let delay = UIApplication.shared.applicationState == .active
                    ? min(Self.retryInterval, max(0.1, next?.timeIntervalSinceNow ?? Self.retryInterval))
                    : Self.retryInterval
                do { try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000)) } catch { return }
                guard !Task.isCancelled else { return }
                guard UIApplication.shared.applicationState == .active else { continue }
                // Each order has its own in-flight task; network latency must not delay the next timer tick.
                Task { await self.luminousPath() }
            }
        }
    }
    func gentleReflectionArc(_ channel: String) {
        guard let callback = crystalExpressionCanvas else { return }
        let pending = callbacks
        callbacks.removeAll()
        for item in pending {
            if item.0 != channel || !callback(item.0, item.1, false) { callbacks.append(item) }
        }
    }
    private func pending(_ product: String?) -> [airyCuriosityCanvas] {
        orders.values.filter { !$0.terminal && (product == nil || $0.product == product) }
    }
    func needsPurchasePresentation(order: String, product: String) -> Bool {
        !crystalInspirationCanvas && !orders.values.contains { $0.order == order }
            && !SKPaymentQueue.default().transactions.contains { $0.transactionState == .purchasing }
    }
    func luminousPath(lunarAffinityCanvas force: Bool = false, auroraPetalRibbon product: String? = nil) async {
        await recoverUnfinishedTransactions(product)
        process(SKPaymentQueue.default().transactions.filter { product == nil || $0.payment.productIdentifier == product })
        let jobs = pending(product).compactMap { verify($0, force: force) }
        for job in jobs { await job.value }
    }
    func lunarReflectionArc(auroraPetalRibbon product: String, airyWonderCanvas order: String, brightMood channel: String) async {
        let record = airyCuriosityCanvas(order: order, product: product, channel: channel, id: UUID())
        guard !product.isEmpty, product.count <= 255 else {
            return emit(record, message: "This product is unavailable. Please try again later.", reason: "productUnavailable")
        }
        guard !order.isEmpty, order.count <= 512 else {
            return emit(record, message: "The purchase request is invalid. Please try again later.", reason: "orderUnavailable")
        }
        // The business order, rather than its SKU, is the unit of deduplication.
        if let existing = orders.values.first(where: { $0.order == order }) {
            guard existing.product == product else {
                return emit(record, message: "The purchase request does not match this order.", reason: "orderUnavailable")
            }
            // Reply to this explicit request without assigning the original order
            // or its successful entitlement to another login session.
            if existing.channel == channel {
                report(existing, showNotice: true)
            } else if existing.reason == "purchaseCancelled" || existing.reason == "purchaseFailed" {
                emit(record, status: existing.reason == "purchaseCancelled" ? "cancelled" : "failed",
                     message: existing.reason == "purchaseCancelled" ? "Purchase cancelled." : "This purchase was not completed.",
                     reason: existing.reason, showNotice: true)
            } else {
                emit(record, status: "pending", message: "This order has already been submitted. Please check your balance; no new payment was started.",
                     reason: "verificationPending", showNotice: true)
            }
            print("[Yalovy IAP] repeated_order productID=\(String(reflecting: product)) sameChannel=\(existing.channel == channel) hasTransaction=\(existing.transactionID != nil)")
            _ = verify(existing)
            return
        }
        guard !crystalInspirationCanvas,
              !SKPaymentQueue.default().transactions.contains(where: { $0.transactionState == .purchasing }) else {
            return emit(record, status: "pending", message: "Please complete the current App Store purchase before trying again.", reason: "purchaseInProgress")
        }
        guard storageReady else {
            return emit(record, message: "Unable to save this purchase safely. Please try again later.", reason: "purchaseFailed")
        }
        crystalInspirationCanvas = true
        onPurchaseActivity?(channel, record.id, true)
        defer {
            crystalInspirationCanvas = false
            onPurchaseActivity?(channel, record.id, false)
        }
        await recoverUnfinishedTransactions(product)
        process(SKPaymentQueue.default().transactions.filter { $0.payment.productIdentifier == product })
        guard unmatchedCompletedTransactions(product).isEmpty,
              !pending(product).contains(where: { $0.transactionID == nil && $0.submitted == true }) else {
            reportUnmatchedPurchase(record)
            return
        }
        guard SKPaymentQueue.canMakePayments() else {
            return emit(record, message: "In-app purchases are unavailable on this device.", reason: "paymentsDisabled")
        }
        do { try save(record, id: record.id) }
        catch { return emit(record, message: "Unable to prepare the purchase. Please try again later.", reason: "purchaseFailed") }
        activeID = record.id
        do {
            let products = try await YalovyStoreRequests.crystalDreamCanvas.products(product)
            await recoverUnfinishedTransactions(record.product)
            process(SKPaymentQueue.default().transactions.filter { $0.payment.productIdentifier == record.product })
            if let existing = orders[record.id.uuidString], existing.transactionID != nil || existing.confirmed {
                if let job = verify(existing, showNotice: true) { await job.value }
                resume(record.id)
                return
            }
            guard unmatchedCompletedTransactions(record.product).isEmpty,
                  !pending(record.product).contains(where: { $0.id != record.id && $0.transactionID == nil && $0.submitted == true }) else {
                resume(record.id)
                reportUnmatchedPurchase(record)
                return
            }
            guard let product = products.first(where: { $0.productIdentifier == record.product }) else {
                resume(record.id)
                return fail(record, message: "This product is unavailable. Please try again later.", reason: "productUnavailable")
            }
            var submitted = record
            submitted.submitted = true
            do { try save(submitted, id: record.id) }
            catch {
                resume(record.id)
                return emit(record, message: "Unable to prepare the purchase. Please try again later.", reason: "purchaseFailed")
            }
            let payment = SKMutablePayment(product: product)
            payment.applicationUsername = record.id.uuidString
            awaitingPaymentResult.insert(record.id)
            await withCheckedContinuation {
                continuation = $0
                // A missing StoreKit callback must not leave the app UI blocked indefinitely.
                paymentWaitTask = Task { [weak self] in
                    do { try await Task.sleep(nanoseconds: UInt64(Self.paymentResponseTimeout * 1_000_000_000)) } catch { return }
                    self?.endPaymentWait(record.id)
                }
                SKPaymentQueue.default().add(payment)
            }
        } catch {
            resume(record.id)
            fail(record, message: "Unable to load this product from the App Store. Please try again later.", reason: "productUnavailable")
        }
    }
    nonisolated func paymentQueue(_ queue: SKPaymentQueue, updatedTransactions transactions: [SKPaymentTransaction]) {
        Task { @MainActor [weak self] in
            guard let self else { return }
            if transactions.contains(where: { [.purchased, .restored].contains($0.transactionState) && self.match($0) == nil }) {
                await self.recoverUnfinishedTransactions(nil)
            }
            self.process(transactions)
        }
    }
    private func process(_ transactions: [SKPaymentTransaction]) {
        for transaction in transactions {
            let matched = match(transaction)
            print("[Yalovy IAP] transaction_update productID=\(String(reflecting: transaction.payment.productIdentifier)) state=\(transaction.transactionState.rawValue) matched=\(matched != nil)")
            guard var order = matched else {
                if [.purchased, .restored].contains(transaction.transactionState), continuation != nil,
                   let id = activeID, let active = orders[id.uuidString], active.product == transaction.payment.productIdentifier {
                    reportUnmatchedPurchase(active)
                    resume(id)
                }
                continue
            }
            let foreground = activeID == order.id
            switch transaction.transactionState {
            case .deferred:
                awaitingPaymentResult.remove(order.id)
                order.reason = "purchasePending"
                if (try? save(order, id: order.id)) != nil { report(order, showNotice: foreground) }
                resume(order.id)
            case .purchased, .restored:
                let initiatedHere = awaitingPaymentResult.remove(order.id) != nil
                if foreground { paymentWaitTask?.cancel(); paymentWaitTask = nil }
                let showNotice = foreground || initiatedHere
                let activityID = initiatedHere && !foreground ? UUID() : nil
                if let activityID { onPurchaseActivity?(order.channel, activityID, true) }
                let job = verify(order, transaction: transaction, justPurchased: showNotice, showNotice: showNotice)
                if foreground {
                    Task { await job?.value; self.resume(order.id) }
                } else if let activityID {
                    Task { [order] in
                        await job?.value
                        self.onPurchaseActivity?(order.channel, activityID, false)
                    }
                }
            case .failed:
                let awaitedResult = awaitingPaymentResult.remove(order.id) != nil
                let showFailure = foreground || awaitedResult
                if let error = transaction.error as NSError? {
                    print("[Yalovy IAP] payment_failed productID=\(String(reflecting: transaction.payment.productIdentifier)) domain=\(String(reflecting: error.domain)) code=\(error.code)")
                }
                if order.confirmed || order.transactionID != nil { report(order, showNotice: showFailure) }
                else {
                    let cancelled = (transaction.error as? SKError)?.code == .paymentCancelled
                    order.reason = cancelled ? "purchaseCancelled" : "purchaseFailed"
                    order.submitted = false
                    do { try save(order, id: order.id) }
                    catch {
                        print("[Yalovy IAP] cancellation_storage_failed")
                        report(order, showNotice: showFailure)
                        resume(order.id)
                        continue
                    }
                    report(order, showNotice: showFailure)
                }
                resume(order.id)
                SKPaymentQueue.default().finishTransaction(transaction)
            default: break
            }
        }
    }
    private func endPaymentWait(_ id: UUID) {
        guard activeID == id, continuation != nil, let order = orders[id.uuidString] else { return }
        let completed = SKPaymentQueue.default().transactions.filter {
            [.purchased, .restored].contains($0.transactionState) && match($0)?.id == id
        }
        if !completed.isEmpty { process(completed); return }
        print("[Yalovy IAP] payment_response_timeout productID=\(String(reflecting: order.product))")
        emit(order, status: "pending", message: "Apple has not returned the payment result yet. You can continue using the app; please do not pay again.",
             reason: "purchasePending", showNotice: true)
        resume(id)
    }
    private func resume(_ id: UUID?) {
        guard activeID == id else { return }
        activeID = nil
        paymentWaitTask?.cancel()
        paymentWaitTask = nil
        let pending = continuation
        continuation = nil
        pending?.resume()
    }
    @discardableResult
    private func verify(_ record: airyCuriosityCanvas, force: Bool = false, transaction: SKPaymentTransaction? = nil,
                        justPurchased: Bool = false, showNotice: Bool = false) -> Task<Void, Never>? {
        var order = orders[record.id.uuidString] ?? record
        guard let id = transaction?.transactionIdentifier ?? order.transactionID else { return nil }
        guard order.transactionID == nil || order.transactionID == id,
              !orders.values.contains(where: { $0.id != order.id && $0.transactionID == id }) else {
            report(order, showNotice: showNotice)
            return nil
        }
        if order.confirmed {
            if let transaction { SKPaymentQueue.default().finishTransaction(transaction) }
            return nil
        }
        guard !order.terminal else { return nil }
        if let job = verifications[order.id] { return job }
        if transaction != nil { order.transaction = id }
        order.reason = nil
        do { try save(order, id: order.id) }
        catch { report(order, showNotice: showNotice); return nil }
        if !force, let next = nextAttempts[order.id], next > Date() { return nil }
        nextAttempts[order.id] = Date().addingTimeInterval(Self.retryInterval)
        let job = Task { [order] in
            defer {
                self.verifications[order.id] = nil
                self.nextAttempts[order.id] = Date().addingTimeInterval(Self.retryInterval)
            }
            do {
                var prepared = self.orders[order.id.uuidString] ?? order
                if prepared.receipt?.isEmpty != false {
                    // Silent recovery never refreshes the Apple receipt or presents an authentication sheet.
                    let data = try await YalovyStoreRequests.crystalDreamCanvas.receipt(force: false, justPurchased: justPurchased)
                    prepared.receipt = data.base64EncodedString()
                    try self.save(prepared, id: prepared.id)
                }
                guard let receipt = prepared.receipt, !receipt.isEmpty else { throw YalovyBError.summerReflectionCanvas }
                // Backend contract: atomically credit once per transaction/order and return success for repeats.
                try await PuppyPlayfulness.lucentCuriosityTrail.confirm(transaction: id, receipt: receipt, order: prepared.order)
                var confirmed = prepared
                confirmed.confirmed = true
                confirmed.receipt = nil
                try self.save(confirmed, id: confirmed.id)
                for item in SKPaymentQueue.default().transactions
                where [.purchased, .restored].contains(item.transactionState)
                    && item.transactionIdentifier == id && self.match(item)?.id == confirmed.id {
                    SKPaymentQueue.default().finishTransaction(item)
                }
                // Keep a lightweight completed-order tombstone to reject duplicate purchase messages.
                self.report(confirmed, showNotice: false)
            } catch { self.report(self.orders[order.id.uuidString] ?? order, showNotice: showNotice) }
        }
        verifications[order.id] = job
        return job
    }
    private func match(_ transaction: SKPaymentTransaction) -> airyCuriosityCanvas? {
        if let key = transaction.payment.applicationUsername, let order = orders[key],
           order.product == transaction.payment.productIdentifier,
           order.transactionID == nil || order.transactionID == transaction.transactionIdentifier { return order }
        guard let id = transaction.transactionIdentifier else { return nil }
        return orders.values.first { $0.transactionID == id && $0.product == transaction.payment.productIdentifier }
    }
    private func unmatchedCompletedTransactions(_ product: String?) -> [SKPaymentTransaction] {
        SKPaymentQueue.default().transactions.filter {
            (product == nil || $0.payment.productIdentifier == product)
                && [.purchased, .restored].contains($0.transactionState) && match($0) == nil
        }
    }
    private func recoverUnfinishedTransactions(_ product: String?) async {
        guard !unmatchedCompletedTransactions(product).isEmpty, let bundleID = Bundle.main.bundleIdentifier else { return }
        for await result in StoreKit.Transaction.unfinished {
            guard case .verified(let transaction) = result, transaction.appBundleID == bundleID,
                  product == nil || transaction.productID == product,
                  let token = transaction.appAccountToken, var order = orders[token.uuidString], order.id == token,
                  !order.terminal || order.confirmed, order.product == transaction.productID else { continue }
            let transactionID = String(transaction.id)
            guard order.transactionID == nil || order.transactionID == transactionID,
                  orders.values.filter({ $0.id == token }).count == 1,
                  !orders.values.contains(where: { $0.id != token && $0.transactionID == transactionID }),
                  unmatchedCompletedTransactions(product).contains(where: {
                      $0.transactionIdentifier == transactionID && $0.payment.productIdentifier == transaction.productID
                  }) else { continue }
            order.transaction = transactionID
            do { try save(order, id: order.id) } catch { continue }
            print("[Yalovy IAP] transaction_recovery productID=\(String(reflecting: order.product)) matched=true")
        }
        for transaction in unmatchedCompletedTransactions(product) {
            print("[Yalovy IAP] transaction_recovery productID=\(String(reflecting: transaction.payment.productIdentifier)) state=\(transaction.transactionState.rawValue) matched=false")
        }
    }
    private func reportUnmatchedPurchase(_ record: airyCuriosityCanvas) {
        emit(record, status: "pending", message: "An earlier App Store purchase still needs to be confirmed. Please do not purchase again.", reason: "purchaseUnknown")
    }
    private func save(_ order: airyCuriosityCanvas?, id: UUID) throws {
        guard storageReady, let url = storageURL else { throw YalovyBError.summerReflectionCanvas }
        var next = orders
        next[id.uuidString] = order
        let data = try JSONEncoder().encode(next)
        try data.write(to: url, options: .atomic)
        orders = next
        UserDefaults.standard.set(data, forKey: AnniversaryMemoir.Storage.purchaseRecordsKey)
    }
    private func fail(_ order: airyCuriosityCanvas, message: String, reason: String) {
        if order.transactionID == nil && !SKPaymentQueue.default().transactions.contains(where: { $0.payment.applicationUsername == order.id.uuidString }) {
            try? save(nil, id: order.id)
        }
        emit(order, message: message, reason: reason)
    }
    private func report(_ order: airyCuriosityCanvas, showNotice: Bool = false) {
        if order.reason == "purchaseCancelled" || order.reason == "purchaseFailed" {
            emit(order, status: order.reason == "purchaseCancelled" ? "cancelled" : "failed",
                 message: order.reason == "purchaseCancelled" ? "Purchase cancelled." : "Unable to complete the purchase. Please try again later.",
                 reason: order.reason, showNotice: showNotice)
            return
        }
        let reason = order.transactionID != nil ? "verificationPending" : order.reason ?? "purchaseUnknown"
        let message = order.confirmed ? "Purchase confirmed." : order.transactionID != nil
            ? "Purchase completed. We’re confirming your balance. Please do not purchase again." : reason == "purchasePending"
            ? "Waiting for purchase approval. Please wait before trying again."
            : "Waiting for Apple to confirm this purchase. Please do not purchase again."
        emit(order, status: order.confirmed ? "verified" : "pending", message: message,
             reason: order.confirmed ? nil : reason, showNotice: showNotice && !order.confirmed)
    }
    private func emit(_ order: airyCuriosityCanvas, status: String = "failed", message: String, reason: String? = nil, showNotice: Bool = true) {
        print("[Yalovy IAP] result productID=\(String(reflecting: order.product)) status=\(status) reason=\(reason ?? "<none>")")
        let payload = GardenForaging.purchaseResult(order: order.order, product: order.product, status: status, message: message, reason: reason)
        let accepted = crystalExpressionCanvas?(order.channel, payload, showNotice) == true
        print("[Yalovy IAP] result_callback productID=\(String(reflecting: order.product)) accepted=\(accepted)")
        if !accepted {
            callbacks = Array((callbacks + [(order.channel, payload, showNotice)]).suffix(32))
        }
    }
}

// Both product lookup and receipt refresh use the existing bounded request delegate.
@MainActor
final class YalovyStoreRequests: NSObject, SKProductsRequestDelegate {
    static let crystalDreamCanvas = YalovyStoreRequests()
    private var refresh: Task<Void, Error>?
    private var pending: [ObjectIdentifier: (SKRequest, CheckedContinuation<[SKProduct], Error>, DispatchWorkItem?)] = [:]

    func products(_ product: String) async throws -> [SKProduct] {
        print("[Yalovy IAP] query_products productID=\(String(reflecting: product))")
        return try await perform(SKProductsRequest(productIdentifiers: [product]), timeout: true)
    }
    private func perform(_ request: SKRequest, timeout: Bool = false) async throws -> [SKProduct] {
        try await withCheckedThrowingContinuation { continuation in
            let work = timeout ? DispatchWorkItem { [weak self] in
                request.cancel()
                self?.complete(ObjectIdentifier(request), .failure(YalovyBError.summerReflectionCanvas))
            } : nil
            pending[ObjectIdentifier(request)] = (request, continuation, work)
            request.delegate = self
            if let work { DispatchQueue.main.asyncAfter(deadline: .now() + 20, execute: work) }
            request.start()
        }
    }
    func receipt(force: Bool, justPurchased: Bool = false) async throws -> Data {
        if !force {
            if let data = try? read() { return data }
            guard justPurchased else { throw YalovyBError.summerReflectionCanvas }
        }
        if let refresh { try await refresh.value }
        else {
            let task = Task { _ = try await perform(SKReceiptRefreshRequest(), timeout: true) }
            refresh = task
            defer { refresh = nil }
            try await task.value
        }
        return try read()
    }
    private func read() throws -> Data {
        guard let url = Bundle.main.appStoreReceiptURL, let data = try? Data(contentsOf: url), !data.isEmpty
        else { throw YalovyBError.summerReflectionCanvas }
        return data
    }
    nonisolated func productsRequest(_ request: SKProductsRequest, didReceive response: SKProductsResponse) {
        print("[Yalovy IAP] products_response validIDs=\(String(reflecting: response.products.map(\.productIdentifier).sorted())) invalidIDs=\(String(reflecting: response.invalidProductIdentifiers.sorted()))")
        finish(request, .success(response.products))
    }
    nonisolated func requestDidFinish(_ request: SKRequest) {
        if !(request is SKProductsRequest) { finish(request, .success([])) }
    }
    nonisolated func request(_ request: SKRequest, didFailWithError error: Error) {
        if request is SKProductsRequest {
            let error = error as NSError
            print("[Yalovy IAP] products_request_failed domain=\(String(reflecting: error.domain)) code=\(error.code)")
        }
        finish(request, .failure(error))
    }
    private nonisolated func finish(_ request: SKRequest, _ result: Result<[SKProduct], Error>) {
        let id = ObjectIdentifier(request)
        Task { @MainActor in self.complete(id, result) }
    }
    private func complete(_ id: ObjectIdentifier, _ result: Result<[SKProduct], Error>) {
        guard let (request, continuation, work) = pending.removeValue(forKey: id) else { return }
        work?.cancel()
        request.delegate = nil
        continuation.resume(with: result)
    }
}
