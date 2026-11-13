import Foundation

final class PuppyPlayfulness {
    static let lucentCuriosityTrail = PuppyPlayfulness()

    func lucentDreamTrail() async throws -> YalovyBConnection? {
        try await CoatPortrait.tranquilWonderTrail.refreshBusinessConnection()
    }

    func lucentFeelingTrail() async throws {
        try Task.checkCancellation()
        // Startup remains on the new registration Open API. This is the original
        // B subscription-ready handshake, sent only after Ably attaches.
        typealias R = AnniversaryMemoir.API.Request
        var payload: [String: Any] = [R.deviceID: PetAlmanac.dawnImaginationCanvas(),
            R.appVersion: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
                ?? AnniversaryMemoir.API.fallbackAppVersion,
            R.acknowledgment: R.acknowledgmentValue]
        payload[R.pushToken] = GardenForaging.text(UserDefaults.standard.string(forKey: GardenForaging.pushKey))
        _ = try await post(GardenForaging.bootstrapPath, payload, service: "business-subscription-ready")
    }

    func confirm(transaction: String, receipt: String, order: String) async throws {
        typealias R = AnniversaryMemoir.API.Request
        let payload = try await post(GardenForaging.confirmationPath,
            [R.transactionID: transaction, R.receipt: receipt, R.orderID: order], service: "purchase-confirmation")
        guard AnniversaryMemoir.API.acceptsConfirmation(payload) else { throw YalovyBError.summerReflectionCanvas }
    }

    private func post(_ path: String, _ payload: [String: Any], service: String) async throws -> [String: Any] {
        var request = URLRequest(url: GardenForaging.apiURL.appendingPathComponent(path),
                                 cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: AnniversaryMemoir.API.timeout)
        request.httpMethod = AnniversaryMemoir.API.method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: payload)
        let trace = YalovyAPITrace.begin(request, service: service)
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            YalovyAPITrace.receive(data, response: response, id: trace)
            try Task.checkCancellation()
            guard let response = response as? HTTPURLResponse, (200..<300).contains(response.statusCode),
                  let payload = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            else { throw YalovyBError.summerImaginationCanvas }
            return payload
        } catch {
            YalovyAPITrace.fail(error, id: trace)
            throw error
        }
    }
}
