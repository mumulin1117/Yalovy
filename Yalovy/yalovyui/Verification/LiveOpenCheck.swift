import Foundation

/// Opt-in Open/H5 smoke check. Never creates a verification session or sends passwords/photos.
@main
struct LiveOpenCheck {
    static func main() async {
        let testEmailRoute = CommandLine.arguments.dropFirst().contains("--test-email-route")
        do {
            let service = YalovyRegistrationService(context: .init(deviceID: "yalovy-native-integration-qa-20261112", pushToken: nil))
            let body = try JSONSerialization.data(withJSONObject: testEmailRoute ? ["treatWalkOwner": "amy@pet.com"] : [:])
            let reply = try await service.send(.open, body: body)
            print("route-check:", testEmailRoute ? "configured-test-email" : "device-only")
            print("Open HTTP:", reply.status, "business-code:", reply.body["momentMemoryNotes"] as? Int ?? -1, "business-success:", reply.succeeded)
            print("isNewUser-type-valid:", reply.body["buddyPlaytimeTraining"] is Bool)
            let destination = YalovyRegistrationDestination(reply: reply)
            print("HTTPS-route-valid:", destination != nil)
            print("credential-object-or-null:", reply.body["sweetCompanionsMood"] is [String: Any] || reply.body["sweetCompanionsMood"] is NSNull)
            guard let destination else { return }
            let request = URLRequest(url: destination.url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 25)
            let (data, response) = try await URLSession.shared.data(for: request)
            print("H5 HTTP:", (response as? HTTPURLResponse)?.statusCode ?? -1)
            guard data.count <= 2 * 1024 * 1024, let html = String(data: data, encoding: .utf8) else {
                print("H5-contract-checkable:", false)
                return
            }
            print("H5-contract-checkable:", true)
            print("welcome-handler-present:", html.contains("yalovyWelcome"))
            print("welcome-source-present:", property("source", equals: "yalovy-welcome", in: html))
            print("welcome-action-present:", property("action", equals: "continue", in: html))
            print("community-handler-present:", html.contains("yalovyCommunityRules"))
            print("community-source-present:", property("source", equals: "yalovy-community-rules", in: html))
            print("community-action-present:", property("action", equals: "acknowledge", in: html))
            // No page execution, asset requests, device identity, URL, token or private body output.
        } catch {
            let value = error as NSError
            print("Smoke check failed:", String(reflecting: type(of: error)), "code:", value.code)
        }
    }

    private static func property(_ key: String, equals value: String, in html: String) -> Bool {
        let pattern = "[\"']?" + NSRegularExpression.escapedPattern(for: key) + "[\"']?\\s*:\\s*[\"']" + NSRegularExpression.escapedPattern(for: value) + "[\"']"
        return html.range(of: pattern, options: .regularExpression) != nil
    }
}
