import Foundation

final class FixtureProtocol: URLProtocol {
    enum Stub {
        case http(Int, Data)
        case failure(URLError.Code)
        case pending
    }
    struct CapturedRequest {
        let url: URL?
        let method: String?
        let headers: [String: String]
        let body: Data
        let timestamp: TimeInterval
    }
    static var status = 200
    static var response = Data()
    static var lastBody = Data()
    private static let lock = NSLock()
    private static var queued: [Stub] = []
    private static var recorded: [CapturedRequest] = []
    static func reset(_ stubs: [Stub]) {
        lock.lock()
        defer { lock.unlock() }
        queued = stubs
        recorded = []
    }
    static var capturedRequests: [CapturedRequest] {
        lock.lock()
        defer { lock.unlock() }
        return recorded
    }
    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        var body = request.httpBody ?? Data()
        if request.httpBody == nil, let stream = request.httpBodyStream {
            stream.open()
            defer { stream.close() }
            var bytes = [UInt8](repeating: 0, count: 4096)
            while stream.hasBytesAvailable {
                let count = stream.read(&bytes, maxLength: bytes.count)
                if count <= 0 { break }
                body.append(contentsOf: bytes.prefix(count))
            }
        }
        Self.lock.lock()
        Self.lastBody = body
        Self.recorded.append(.init(url: request.url, method: request.httpMethod,
            headers: request.allHTTPHeaderFields ?? [:], body: body, timestamp: ProcessInfo.processInfo.systemUptime))
        let stub = Self.queued.isEmpty ? Stub.http(Self.status, Self.response) : Self.queued.removeFirst()
        Self.lock.unlock()
        let status: Int
        let response: Data
        switch stub {
        case .http(let code, let data): status = code; response = data
        case .failure(let code):
            client?.urlProtocol(self, didFailWithError: URLError(code))
            return
        case .pending: return
        }
        client?.urlProtocol(self, didReceive: HTTPURLResponse(url: request.url!, statusCode: status, httpVersion: nil,
            headerFields: ["Content-Type": "application/json"])!, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: response)
        client?.urlProtocolDidFinishLoading(self)
    }
    override func stopLoading() {}
}

@main
struct ProtocolChecks {
    static var checks = 0
    static func expect(_ value: @autoclosure () -> Bool, _ note: String) {
        checks += 1
        if !value() { fatalError("FAILED: " + note) }
    }
    static func invalid(_ operation: () throws -> Void, _ note: String) {
        do { try operation(); fatalError("FAILED: " + note) } catch { checks += 1 }
    }
    static func json(_ value: Any) throws -> Data { try JSONSerialization.data(withJSONObject: value, options: [.sortedKeys]) }
    static func serialized(_ value: Any) throws -> String { String(decoding: try json(value), as: UTF8.self) }
    static func waitForFixtureRequests(_ count: Int) async throws {
        let deadline = ProcessInfo.processInfo.systemUptime + 2
        while FixtureProtocol.capturedRequests.count < count, ProcessInfo.processInfo.systemUptime < deadline {
            try await Task.sleep(nanoseconds: 10_000_000)
        }
        expect(FixtureProtocol.capturedRequests.count >= count, "Fixture received expected request")
    }
    static func expectRetryRequests(_ requests: [FixtureProtocol.CapturedRequest], count: Int,
                                    matching baseline: URLRequest, body: Data) {
        expect(requests.count == count, "Open retries stop immediately at successful destination")
        let expectedHeaders = Dictionary(uniqueKeysWithValues: (baseline.allHTTPHeaderFields ?? [:]).map { ($0.key.lowercased(), $0.value) })
        let initialHeaders = requests.first.map { Dictionary(uniqueKeysWithValues: $0.headers.map { ($0.key.lowercased(), $0.value) }) }
        for (index, request) in requests.enumerated() {
            let headers = Dictionary(uniqueKeysWithValues: request.headers.map { ($0.key.lowercased(), $0.value) })
            expect(request.url == baseline.url && request.method == "POST", "Retries only call documented Open route")
            expect(headers == initialHeaders && expectedHeaders.allSatisfy { headers[$0.key] == $0.value }, "Open retry headers and device identity unchanged")
            expect(request.body == body, "Open retry body bytes unchanged")
            if index > 0 {
                expect(request.timestamp - requests[index - 1].timestamp >= 1.45, "Failed Open waits 1.5 seconds before next request")
            }
        }
    }
    static func main() async throws {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [FixtureProtocol.self]
        let service = YalovyRegistrationService(context: .init(deviceID: "fixture-device", pushToken: nil),
            network: URLSession(configuration: configuration))
        let encoded = try json(["treatWalkOwner": "fixture@example.com"])
        let open = try service.request(.open, body: encoded)
        expect(open.url?.absoluteString == "https://yalovymuse.online/snuggle8/sweet/playtime", "Whitelisted alias URL")
        expect(open.httpMethod == "POST", "POST transport")
        expect(open.value(forHTTPHeaderField: "whiskerCollarOwner") == "39400055", "Project identity")
        expect(open.value(forHTTPHeaderField: "warmthRoutineMoment") == "1.0.0", "Service version")
        expect(open.value(forHTTPHeaderField: "napOwnerTraining") == "fixture-device", "Stable device")
        expect(open.value(forHTTPHeaderField: "appId") == nil, "No mixed original headers")
        expect(open.httpBody == encoded, "H5 JSON bytes unchanged")
        expect(service.context.bridgeValue["appId"] as? String == "39400055", "H5 context identity")
        expect(service.context.bridgeValue["deviceId"] as? String == "fixture-device", "H5 same device")
        expect((service.context.bridgeValue["paths"] as? [String: String])?.count == 5, "H5 complete route inventory")
        expect(service.context.bridgeValue["pushToken"] == nil, "No historical push token")
        invalid({ _ = try service.request(.open, body: Data()) }, "Empty body rejected")
        invalid({ _ = try service.request(.open, body: Data("[]".utf8)) }, "JSON object required")
        invalid({ _ = try service.request(.open, body: Data("{".utf8)) }, "Malformed JSON rejected")
        invalid({ _ = try service.request(.open, body: Data(count: 128 * 1024 + 1)) }, "JSON transport bound")
        invalid({ _ = try service.request(.open, body: encoded, contentType: "text/html") }, "Unexpected JSON MIME rejected")
        invalid({ _ = try service.request(.open, body: encoded, reportID: "fixture") }, "Report header only for image")
        let invalidDevice = YalovyRegistrationService(context: .init(deviceID: "fixture\r\nInjected: true", pushToken: nil))
        invalid({ _ = try invalidDevice.request(.open, body: encoded) }, "Device header injection rejected")
        let multipart = Data("--Yalovy-fixture\r\nfixture-h5-encoded-bytes\r\n--Yalovy-fixture--\r\n".utf8)
        let image = try service.request(.image, body: multipart, contentType: "multipart/form-data; boundary=Yalovy-fixture", reportID: "fixture-report")
        expect(image.httpBody == multipart, "H5 multipart bytes unchanged")
        expect(image.value(forHTTPHeaderField: "galleryMeetupGentle") == "fixture-report", "Upload report header")
        expect(image.value(forHTTPHeaderField: "napOwnerTraining") == "fixture-device", "Upload common identity")
        invalid({ _ = try service.request(.image, body: multipart, contentType: "multipart/form-data; boundary=fixture") }, "Upload report required")
        invalid({ _ = try service.request(.image, body: multipart, contentType: "multipart/form-data; boundary=fixture", reportID: "fixture\nInjected: true") }, "Report header injection rejected")
        invalid({ _ = try service.request(.image, body: multipart, contentType: "multipart/form-data; boundary=fixture\r\nInjected: true", reportID: "fixture") }, "Content type injection rejected")
        invalid({ _ = try service.request(.image, body: Data(count: 21 * 1024 * 1024 + 1), contentType: "multipart/form-data; boundary=fixture", reportID: "fixture") }, "Multipart transport bound")
        let token: [String: Any] = ["keyName": "fixture", "nonce": "fixture", "capability": "{}", "timestamp": 1]
        let wire: [String: Any] = ["momentMemoryNotes": 0, "moodGallerySnuggle": "ok", "buddyPlaytimeTraining": false,
            "smileFurryMemory": "https://example.com/welcome", "sweetCompanionsMood": token]
        FixtureProtocol.response = try json(wire)
        let successful = try await service.send(.open, body: encoded)
        expect(successful.succeeded, "Mocked transport success")
        expect(successful.body["code"] == nil, "Native does not normalize the API envelope")
        expect(NSDictionary(dictionary: successful.body["sweetCompanionsMood"] as! [String: Any]).isEqual(to: token), "Credential object stays unchanged")
        expect(YalovyRegistrationDestination(reply: successful)?.url.absoluteString == "https://example.com/welcome", "Native authorizes raw H5 destination")
        expect(!YalovyRegistrationReply(status: 200, body: ["momentMemoryNotes": true]).succeeded, "Boolean code not success")
        expect(!YalovyRegistrationReply(status: 200, body: ["momentMemoryNotes": "0"]).succeeded, "String code not success")
        expect(!YalovyRegistrationReply(status: 503, body: wire).succeeded, "HTTP error not success")
        for url in ["http://example.com", "javascript:alert(1)", "file:///tmp/a", "https://user:secret@example.com", " https://example.com", "https://example.com/a\nb"] {
            expect(YalovyRegistrationDestination.validURL(url) == nil, "Unsafe destination rejected")
        }
        let fallback = YalovyRegistrationReply(status: 200, body: ["momentMemoryNotes": 0, "smileFurryMemory": "https://example.com/welcome", "sweetCompanionsMood": NSNull()])
        expect(YalovyRegistrationDestination(reply: fallback)?.credential == nil, "Null credential does not initialize a socket")
        FixtureProtocol.response = try json(["momentMemoryNotes": 0, "moodGallerySnuggle": "ok", "smileFurryMemory": "javascript:alert(1)"])
        do { _ = try await service.send(.open, body: encoded); fatalError("FAILED: invalid terminal URL") } catch { checks += 1 }
        FixtureProtocol.status = 429
        FixtureProtocol.response = try json(["momentMemoryNotes": 429, "moodGallerySnuggle": "rate limited"])
        let limited = try await service.send(.open, body: encoded)
        expect(limited.status == 429 && !limited.succeeded, "HTTP rate limit preserved")
        FixtureProtocol.status = 503
        FixtureProtocol.response = Data("unavailable".utf8)
        let unavailable = try await service.send(.open, body: encoded)
        expect(unavailable.status == 503 && unavailable.body["momentMemoryNotes"] as? Int == 503, "Non-JSON error returns controlled alias envelope")
        FixtureProtocol.status = 200
        do { _ = try await service.send(.open, body: encoded); fatalError("FAILED: invalid success body") } catch { checks += 1 }
        FixtureProtocol.response = try json(wire)
        let refreshed = try await service.sendOpen()
        expect(refreshed.succeeded, "Background business refresh uses Open")
        let refreshBody = FixtureProtocol.lastBody
        let refreshObject = try JSONSerialization.jsonObject(with: refreshBody) as? [String: Any]
        expect(refreshObject?.isEmpty == true, "Background refresh has no email or password")
        let refreshRequest = try service.request(.open, body: refreshBody)
        FixtureProtocol.reset([
            .http(503, try json(wire)),
            .http(200, try json(["momentMemoryNotes": 503, "moodGallerySnuggle": "unavailable"])),
            .http(200, try json(wire))
        ])
        let retried = try await service.sendOpen()
        expect(retried.succeeded, "Background Open retries both HTTP and business failures until success")
        expectRetryRequests(FixtureProtocol.capturedRequests, count: 3, matching: refreshRequest, body: refreshBody)
        FixtureProtocol.reset([
            .failure(.timedOut),
            .http(200, Data("not JSON".utf8)),
            .http(200, try json(["momentMemoryNotes": 0, "moodGallerySnuggle": "ok", "buddyPlaytimeTraining": false])),
            .http(200, try json(["momentMemoryNotes": 0, "moodGallerySnuggle": "ok", "buddyPlaytimeTraining": false,
                                  "smileFurryMemory": "http://example.com/unsafe"])),
            .http(200, try json(wire))
        ])
        let recovered = try await service.sendOpen()
        expect(YalovyRegistrationDestination(reply: recovered) != nil, "Open recovers from network, JSON and invalid destination failures")
        expectRetryRequests(FixtureProtocol.capturedRequests, count: 5, matching: refreshRequest, body: refreshBody)
        FixtureProtocol.reset([])
        let invalidBackground = YalovyRegistrationService(context: .init(deviceID: "invalid\r\ndevice", pushToken: nil),
            network: URLSession(configuration: configuration))
        let invalidStarted = ProcessInfo.processInfo.systemUptime
        do { _ = try await invalidBackground.sendOpen(); fatalError("FAILED: invalid background Open configuration") }
        catch { checks += 1 }
        expect(ProcessInfo.processInfo.systemUptime - invalidStarted < 1, "Invalid local Open configuration fails without retry delay")
        expect(FixtureProtocol.capturedRequests.isEmpty, "Invalid local configuration never sends an Open request")
        FixtureProtocol.reset([.http(503, try json(["momentMemoryNotes": 503]))])
        let waitingOpen = Task { try await service.sendOpen() }
        try await waitForFixtureRequests(1)
        try await Task.sleep(nanoseconds: 100_000_000)
        let waitingCancelled = ProcessInfo.processInfo.systemUptime
        waitingOpen.cancel()
        do { _ = try await waitingOpen.value; fatalError("FAILED: cancelled retry wait") }
        catch { expect(error is CancellationError, "Retry wait propagates cancellation") }
        expect(ProcessInfo.processInfo.systemUptime - waitingCancelled < 1, "Retry wait cancels immediately")
        try await Task.sleep(nanoseconds: 1_600_000_000)
        expect(FixtureProtocol.capturedRequests.count == 1, "Cancelled retry wait never sends a later Open request")
        FixtureProtocol.reset([.pending])
        let inFlightOpen = Task { try await service.sendOpen() }
        try await waitForFixtureRequests(1)
        let inFlightCancelled = ProcessInfo.processInfo.systemUptime
        inFlightOpen.cancel()
        do { _ = try await inFlightOpen.value; fatalError("FAILED: cancelled in-flight Open") }
        catch { expect(error is CancellationError, "In-flight Open propagates cancellation") }
        expect(ProcessInfo.processInfo.systemUptime - inFlightCancelled < 1, "In-flight Open cancels immediately")
        try await Task.sleep(nanoseconds: 1_600_000_000)
        expect(FixtureProtocol.capturedRequests.count == 1, "Cancelled in-flight Open never retries")
        FixtureProtocol.reset([])
        let privateService = YalovyRegistrationService(context: .init(deviceID: "private-device-sentinel", pushToken: "private-push-sentinel"))
        var privateRequest = try privateService.request(.result, body: json([
            "circleCornerFurry": "private-session-sentinel", "circleCuriousPlayful": "private-image-sentinel",
            "treatWalkOwner": "private-email@example.com", "cuddleDiscoverPlayful": "private-password-sentinel",
            "charmTinyMoment": "Private Name Sentinel", "companionsCharmFeed": "1999-12-25"
        ]))
        privateRequest.setValue("private-cookie-sentinel", forHTTPHeaderField: "Cookie")
        let requestLog = try serialized(YalovyAPITrace.requestRecord(privateRequest, service: "fixture", id: "fixture-trace"))
        for secret in ["private-device-sentinel", "private-push-sentinel", "private-session-sentinel", "private-image-sentinel",
                       "private-email@example.com", "private-password-sentinel", "Private Name Sentinel", "1999-12-25", "private-cookie-sentinel"] {
            expect(!requestLog.contains(secret), "Request trace excludes private data")
        }
        expect(requestLog.contains("39400055") && requestLog.contains("naptime2"), "Request route and project remain diagnostic")
        let privateResponse: [String: Any] = ["momentMemoryNotes": 0, "moodGallerySnuggle": "echo private-email@example.com",
            "buddyPlaytimeTraining": false, "naptimeTailMood": "PENDING",
            "smileFurryMemory": "https://example.com/index.html?token=private-url-token#private-fragment",
            "sweetCompanionsMood": ["token": "private-access-token", "mac": "private-signed-mac"],
            "unrecognized": ["echo": "private-password-sentinel"]]
        let responseLog = try serialized(YalovyAPITrace.responseRecord(try json(privateResponse),
            response: HTTPURLResponse(url: privateRequest.url!, statusCode: 200, httpVersion: nil,
                headerFields: ["Content-Type": "application/json", "Set-Cookie": "private-response-cookie"])!, id: "fixture-trace"))
        for secret in ["private-email@example.com", "private-url-token", "private-fragment", "private-access-token",
                       "private-signed-mac", "private-password-sentinel", "private-response-cookie"] {
            expect(!responseLog.contains(secret), "Response trace excludes credentials and server echoes")
        }
        expect(responseLog.contains("PENDING") && responseLog.contains("\"momentMemoryNotes\":0") && responseLog.contains("\"status\":200"), "Response processing state remains diagnostic")
        let credentialURL = URL(string: "https://private-user:private-pass@main.realtime.ably.net/keys/private-key/requestToken?accessToken=private-query")!
        expect(!YalovyAPITrace.safeURL(credentialURL).contains("private-"), "URL trace removes credential values")
        let imageRequest = try privateService.request(.image, body: Data("private-biometric-bytes".utf8),
            contentType: "multipart/form-data; boundary=fixture", reportID: "private-upload-report")
        let imageLog = try serialized(YalovyAPITrace.requestRecord(imageRequest, service: "fixture", id: "fixture-trace"))
        expect(!imageLog.contains("private-biometric-bytes") && !imageLog.contains("private-upload-report") && imageLog.contains("multipart body omitted"), "Multipart traces exclude image bytes")
        let socketLog = try serialized(YalovyAPITrace.sanitized(["action": 15, "channel": "private-channel",
            "messages": [["data": "{\"event\":\"pay\",\"orderCode\":\"private-order\",\"email\":\"private-email@example.com\"}"]]]))
        expect(socketLog.contains("\"event\":\"pay\"") && socketLog.contains("\"action\":15"), "Socket protocol remains diagnostic")
        expect(!socketLog.contains("private-channel") && !socketLog.contains("private-order") && !socketLog.contains("private-email@example.com"), "Socket business data redacted")
        let nonJSONLog = try serialized(YalovyAPITrace.responseRecord(Data("private-non-json-text".utf8),
            response: HTTPURLResponse(url: privateRequest.url!, statusCode: 503, httpVersion: nil, headerFields: nil)!, id: "fixture-trace"))
        expect(!nonJSONLog.contains("private-non-json-text") && nonJSONLog.contains("body omitted"), "Private non-JSON body omitted")
        let invalidMetadataLog = try serialized(YalovyAPITrace.sanitized(["appId": "private-metadata-sentinel", "region": "private-metadata-sentinel", "Content-Type": "private-metadata-sentinel"]))
        expect(!invalidMetadataLog.contains("private-metadata-sentinel"), "Metadata cannot bypass redaction")
        func errorRecord(_ message: Any?, field: String = "moodGallerySnuggle", status: Int = 503) throws -> [String: Any] {
            var body: [String: Any] = ["momentMemoryNotes": status]
            if let message { body[field] = message }
            return YalovyAPITrace.responseRecord(try json(body), response: HTTPURLResponse(url: privateRequest.url!,
                statusCode: status, httpVersion: nil, headerFields: ["Content-Type": "application/json"])!, id: "fixture-trace")
        }
        let technicalRecord = try errorRecord("AWS Rekognition liveness AccessDeniedException; upstream third-party downstream Open failed: delivery Redis cache expired SessionNotFoundException timeout image S3 OSS token invalid response missing configuration")
        expect(technicalRecord["messageHints"] as? [String] == ["aws", "liveness", "permission", "upstream", "third_party", "downstream", "open", "failed", "delivery", "cache", "expired", "session_not_found", "timeout", "image", "object_storage", "token", "invalid", "response", "missing", "configuration"], "Error message emits only fixed keyword hints")
        for phrase in ["thirdparty open failed", "THIRD-PARTY OPEN FAILED", "third party Open failed"] {
            let record = try errorRecord(phrase, field: "message")
            expect(record["messageHints"] as? [String] == ["third_party", "open", "failed"], "Original message supports fixed case-insensitive phrases")
        }
        let echoedMessage = "Open failed for private-email@example.com password private-password-sentinel device private-device-sentinel verification private-session-sentinel image private-image-sentinel token private-token-sentinel signed URL https://example.com/private-signed-path?token=private-url-token; face private-biometric-bytes"
        let echoedRecord = try errorRecord(echoedMessage)
        let echoedLog = try serialized(echoedRecord)
        for secret in [echoedMessage, "private-email@example.com", "private-password-sentinel", "private-device-sentinel",
                       "private-session-sentinel", "private-image-sentinel", "private-token-sentinel", "private-signed-path", "private-url-token", "private-biometric-bytes"] {
            expect(!echoedLog.contains(secret), "Keyword hints never expose echoed private data")
        }
        expect(echoedRecord["messageHints"] as? [String] == ["open", "failed", "image", "token"], "Echoed text contributes only fixed vocabulary labels")
        expect((echoedRecord["body"] as? [String: Any])?["moodGallerySnuggle"] as? String == "[redacted text]", "Original server message remains redacted")
        let substrings = try errorRecord("flaws reopened tokenized deliveryman missingness configurationless")
        expect(substrings["messageHints"] as? [String] == ["unclassified"], "Keywords require whole words instead of private string substrings")
        let unknownMessages: [Any?] = [nil, NSNull(), 503, ["message": "AWS"], "unrecognized private-value", String(repeating: "AWS ", count: 1025)]
        for message in unknownMessages {
            let record = try errorRecord(message)
            expect(record["messageHints"] as? [String] == ["unclassified"], "Unknown malformed or oversized message stays unclassified")
        }
        let successRecord = try errorRecord("AWS Open failed", status: 200)
        expect(successRecord["messageHints"] == nil, "Success responses do not receive error-message hints")
        let clientErrorRecord = try errorRecord("invalid response", status: 400)
        expect(clientErrorRecord["messageHints"] as? [String] == ["invalid", "response"], "Client error hints preserve the HTTP status")
        expect(clientErrorRecord["status"] as? Int == 400, "Diagnostic hints do not change response status")
        let phraseRecord = try errorRecord("Access denied: session not found; request timed out")
        expect(phraseRecord["messageHints"] as? [String] == ["permission", "session_not_found", "timeout"], "Fixed multiword technical hints")
        let technicalLog = try serialized(technicalRecord)
        expect(technicalLog.contains("messageHints") && !technicalLog.contains("errorCause"), "Diagnostic name states message hints rather than a root-cause conclusion")
        print("PASS: \(checks) native transport/privacy assertions; no live backend or biometric sessions used.")
    }
}
