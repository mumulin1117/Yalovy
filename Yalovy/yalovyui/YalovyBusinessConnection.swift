import CryptoKit
import Foundation

private actor YalovyIssuedCredentials {
    static let shared = YalovyIssuedCredentials()
    private var issued: [String: [String: Any]] = [:]
    private var pending: [String: Task<[String: Any], Error>] = [:]

    func token(for credential: [String: Any], device: String) async throws -> [String: Any] {
        guard let key = credential["keyName"] as? String, !key.isEmpty, key.count <= 256,
              !key.contains("/"), !key.contains("?"), !key.contains("#"),
              credential["mac"] is String, credential["nonce"] is String, credential["timestamp"] is NSNumber else {
            throw YalovyRegistrationError.invalidResponse
        }
        let body = try JSONSerialization.data(withJSONObject: credential, options: [.sortedKeys])
        let identifier = device + ":" + SHA256.hash(data: body).map { String(format: "%02x", $0) }.joined()
        let now = Date().timeIntervalSince1970 * 1000
        issued = issued.filter { ($0.value["expires"] as? Double ?? 0) > now + 30_000 }
        if let value = issued[identifier] { return value }
        if let task = pending[identifier] { return try await task.value }
        let task = Task { () throws -> [String: Any] in
            let endpoint = URL(string: "https://main.realtime.ably.net")!.appendingPathComponent("keys").appendingPathComponent(key).appendingPathComponent("requestToken")
            var request = URLRequest(url: endpoint, timeoutInterval: 15)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = body // Preserve signed values exactly; never generate a MAC on-device.
            let trace = YalovyClawFermentSpelt.begin(request, service: "business-token")
            do {
                let (data, response) = try await URLSession.shared.data(for: request)
                YalovyClawFermentSpelt.receive(data, response: response, id: trace)
                guard let response = response as? HTTPURLResponse, (200..<300).contains(response.statusCode),
                      data.count <= 1_048_576, let value = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                      value["token"] is String else { throw YalovyRegistrationError.unavailable }
                return value
            } catch {
                YalovyClawFermentSpelt.fail(error, id: trace)
                throw error
            }
        }
        pending[identifier] = task
        defer { pending[identifier] = nil }
        let value = try await task.value
        if issued.count >= 16 { issued.removeAll() }
        issued[identifier] = value
        return value
    }
}

extension YalovyRegistrationService {
    func businessConnection(for destination: YalovyRegistrationDestination) async throws -> YalovyBConnection? {
        // The documented null-token fallback must not initialize a connection.
        guard let credential = destination.credential else { return nil }
        let details: [String: Any]
        if credential["token"] is String { details = credential }
        else if credential["keyName"] is String {
            details = try await YalovyIssuedCredentials.shared.token(for: credential, device: context.deviceID)
        } else { return nil }
        try Task.checkCancellation()
        guard let token = GardenForaging.text(details["token"]),
              let capability = details["capability"] as? String, let bytes = capability.data(using: .utf8),
              let channels = (try? JSONSerialization.jsonObject(with: bytes)) as? [String: [String]] else { return nil }
        let permitted = channels.filter { !$0.key.contains("*") && ($0.value.contains("subscribe") || $0.value.contains("*")) }
        // Ambiguous or wildcard capabilities do not authorize guessing a business channel.
        guard permitted.count == 1, let channel = permitted.keys.first else { return nil }
        var socket = URLComponents(string: "wss://main.realtime.ably.net/")!
        // Ably retired protocol v1 (including 1.2); it rejects these sockets
        // with 80024 even when token creation has succeeded.
        socket.queryItems = [URLQueryItem(name: "accessToken", value: token), URLQueryItem(name: "format", value: "json"), URLQueryItem(name: "v", value: "2")]
        guard let socketURL = socket.url else { return nil }
        return YalovyBConnection(pageURL: destination.url, channel: channel, socketURL: socketURL)
    }
}
