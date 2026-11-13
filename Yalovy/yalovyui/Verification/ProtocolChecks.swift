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
        let encoded = try json(["email": "fixture@example.com"])
        let open = try service.request(.open, body: encoded)
        expect(open.url?.absoluteString == "https://yalovymuse.online/client/face-verification/open", "Whitelisted v2 URL")
        expect(open.httpMethod == "POST", "POST transport")
        expect(open.value(forHTTPHeaderField: "appId") == "39400055", "Project identity")
        expect(open.value(forHTTPHeaderField: "appVersion") == "1.0.0", "Service version")
        expect(open.value(forHTTPHeaderField: "deviceNo") == "fixture-device", "Stable device")
        expect(open.value(forHTTPHeaderField: "whiskerCollarOwner") == nil, "No alias headers")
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
        let invalidDevice = YalovyRegistrationService(context: .init(deviceID: "fixture\r\nInjected: true", pushToken: nil))
        invalid({ _ = try invalidDevice.request(.open, body: encoded) }, "Device header injection rejected")
        let headers = ["Content-Type": "application/json", "appId": "39400055", "appVersion": "1.0.0", "deviceNo": "fixture-device"]
        let emailCheck = try service.request(.userStatus, body: encoded, headers: headers)
        expect(emailCheck.url?.path == "/client/face-verification/user-status", "V2 email check route")
        var wrongHeaders = headers
        wrongHeaders["deviceNo"] = "different-device"
        invalid({ _ = try service.request(.open, body: encoded, headers: wrongHeaders) }, "Mismatched H5 identity rejected")
        wrongHeaders = headers; wrongHeaders["appid"] = "39400055"
        invalid({ _ = try service.request(.open, body: encoded, headers: wrongHeaders) }, "Duplicate case-insensitive headers rejected")
        wrongHeaders = headers; wrongHeaders["Authorization"] = "unexpected"
        invalid({ _ = try service.request(.open, body: encoded, headers: wrongHeaders) }, "Extra transport headers rejected")
        invalid({ _ = try service.request(.session, body: encoded, contentType: "multipart/form-data; boundary=fixture") }, "V2 has no upload interface")
        let token: [String: Any] = ["keyName": "fixture", "nonce": "fixture", "capability": "{}", "timestamp": 1]
        let wire: [String: Any] = ["code": 0, "message": "ok", "isNewUser": false,
            "h5Url": "https://example.com/welcome", "longtoken": token]
        FixtureProtocol.response = try json(wire)
        let successful = try await service.send(.open, body: encoded)
        expect(successful.succeeded, "Mocked transport success")
        expect(successful.body["momentMemoryNotes"] == nil, "Native does not add aliases to the API envelope")
        expect(NSDictionary(dictionary: successful.body["longtoken"] as! [String: Any]).isEqual(to: token), "Credential object stays unchanged")
        expect(YalovyRegistrationDestination(reply: successful)?.url.absoluteString == "https://example.com/welcome", "Native authorizes raw H5 destination")
        expect(!YalovyRegistrationReply(status: 200, body: ["code": true]).succeeded, "Boolean code not success")
        expect(!YalovyRegistrationReply(status: 200, body: ["code": "0"]).succeeded, "String code not success")
        expect(!YalovyRegistrationReply(status: 503, body: wire).succeeded, "HTTP error not success")
        FixtureProtocol.response = try json(["code": 0, "message": "OK", "isNewUser": true, "h5Url": "unused-by-email-check"])
        let emailReply = try await service.send(.userStatus, body: encoded)
        expect(emailReply.body["h5Url"] as? String == "unused-by-email-check", "Non-navigation responses retain unused fields without native interpretation")
        for url in ["http://example.com", "javascript:alert(1)", "file:///tmp/a", "https://user:secret@example.com", " https://example.com", "https://example.com/a\nb"] {
            expect(YalovyRegistrationDestination.validURL(url) == nil, "Unsafe destination rejected")
        }
        let fallback = YalovyRegistrationReply(status: 200, body: ["code": 0, "h5Url": "https://example.com/welcome", "longtoken": NSNull()])
        expect(YalovyRegistrationDestination(reply: fallback)?.credential == nil, "Null credential does not initialize a socket")
        FixtureProtocol.response = try json(["code": 0, "message": "ok", "h5Url": "javascript:alert(1)"])
        do { _ = try await service.send(.open, body: encoded); fatalError("FAILED: invalid terminal URL") } catch { checks += 1 }
        FixtureProtocol.status = 429
        FixtureProtocol.response = try json(["code": 429, "message": "rate limited"])
        let limited = try await service.send(.open, body: encoded)
        expect(limited.status == 429 && !limited.succeeded, "HTTP rate limit preserved")
        FixtureProtocol.status = 503
        FixtureProtocol.response = Data("unavailable".utf8)
        let unavailable = try await service.send(.open, body: encoded)
        expect(unavailable.status == 503 && unavailable.body["code"] as? Int == 503, "Non-JSON error returns controlled original envelope")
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
            .http(200, try json(["code": 503, "message": "unavailable"])),
            .http(200, try json(wire))
        ])
        let retried = try await service.sendOpen()
        expect(retried.succeeded, "Background Open retries both HTTP and business failures until success")
        expectRetryRequests(FixtureProtocol.capturedRequests, count: 3, matching: refreshRequest, body: refreshBody)
        FixtureProtocol.reset([
            .failure(.timedOut),
            .http(200, Data("not JSON".utf8)),
            .http(200, try json(["code": 0, "message": "ok", "isNewUser": false])),
            .http(200, try json(["code": 0, "message": "ok", "isNewUser": false,
                                  "h5Url": "http://example.com/unsafe"])),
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
        FixtureProtocol.reset([.http(503, try json(["code": 503]))])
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
            "verificationId": "private-session-sentinel", "referenceImageId": "private-image-sentinel",
            "email": "private-email@example.com", "password": "private-password-sentinel",
            "nickname": "Private Name Sentinel", "birthday": "1999-12-25"
        ]))
        privateRequest.setValue("private-cookie-sentinel", forHTTPHeaderField: "Cookie")
        let requestLog = try serialized(YalovyAPITrace.requestRecord(privateRequest, service: "fixture", id: "fixture-trace"))
        for secret in ["private-device-sentinel", "private-push-sentinel", "private-session-sentinel", "private-image-sentinel",
                       "private-email@example.com", "private-password-sentinel", "Private Name Sentinel", "1999-12-25", "private-cookie-sentinel"] {
            expect(!requestLog.contains(secret), "Request trace excludes private data")
        }
        expect(requestLog.contains("39400055") && requestLog.contains("face-verification"), "Request route and project remain diagnostic")
        let privateResponse: [String: Any] = ["code": 0, "message": "echo private-email@example.com",
            "isNewUser": false, "status": "PENDING",
            "h5Url": "https://example.com/index.html?token=private-url-token#private-fragment",
            "longtoken": ["token": "private-access-token", "mac": "private-signed-mac"],
            "unrecognized": ["echo": "private-password-sentinel"]]
        let responseLog = try serialized(YalovyAPITrace.responseRecord(try json(privateResponse),
            response: HTTPURLResponse(url: privateRequest.url!, statusCode: 200, httpVersion: nil,
                headerFields: ["Content-Type": "application/json", "Set-Cookie": "private-response-cookie"])!, id: "fixture-trace"))
        for secret in ["private-email@example.com", "private-url-token", "private-fragment", "private-access-token",
                       "private-signed-mac", "private-password-sentinel", "private-response-cookie"] {
            expect(!responseLog.contains(secret), "Response trace excludes credentials and server echoes")
        }
        expect(responseLog.contains("PENDING") && responseLog.contains("\"code\":0") && responseLog.contains("\"status\":200"), "Response processing state remains diagnostic")
        let credentialURL = URL(string: "https://private-user:private-pass@main.realtime.ably.net/keys/private-key/requestToken?accessToken=private-query")!
        expect(!YalovyAPITrace.safeURL(credentialURL).contains("private-"), "URL trace removes credential values")
        var imageRequest = URLRequest(url: YalovyRegistrationService.baseURL)
        imageRequest.httpBody = Data("private-biometric-bytes".utf8)
        imageRequest.setValue("multipart/form-data; boundary=fixture", forHTTPHeaderField: "Content-Type")
        imageRequest.setValue("private-upload-report", forHTTPHeaderField: "reportId")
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
        func errorRecord(_ message: Any?, field: String = "message", status: Int = 503) throws -> [String: Any] {
            var body: [String: Any] = ["code": status]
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
        expect((echoedRecord["body"] as? [String: Any])?["message"] as? String == "[redacted text]", "Original server message remains redacted")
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
        let privateObject: [String: Any] = ["code": 817240, "timestamp": 817241, "status": "PENDING",
            "appId": YalovyRegistrationContext.appID, "nested": ["expiresInSeconds": 817242, "echo": "private-object-sentinel"]]
        for field in ["email", "password", "nickname", "birthday", "deviceNo", "pushToken", "verificationId", "referenceImageId",
                      "sessionId", "identityPoolId", "longtoken", "tokenResult", "payload", "receipt", "transactionId", "callbackResult", "orderCode", "channel"] {
            let hidden = YalovyAPITrace.sanitized([field: privateObject]) as! [String: Any]
            expect(hidden[field] as? String == "[redacted]", "Private canonical/B outer field hides entire object including diagnostic keys")
            expect(hidden.count == 1, "Private outer field retains its original key")
        }
        for (field, value) in [("momentMemoryNotes", "817243"), ("napTimeTailMood", "PENDING"),
                               ("smileFurryMemory", "https://example.com/index.html?private-query=value"),
                               ("whiskerCollarOwner", YalovyRegistrationContext.appID), ("warmthRoutineMoment", "1.0.0"),
                               ("feedFriendshipMemory", "ap-northeast-1")] {
            expect(YalovyAPITrace.sanitized(value, key: field) as? String == "[redacted text]", "Retired aliases are not public log metadata")
        }
        expect(YalovyAPITrace.sanitized(817244, key: "momentMemoryNotes") as? String == "[redacted]", "Retired numeric alias has no diagnostic exception")
        let originalBData = YalovyAPITrace.sanitized(["data": try serialized(["event": "pay", "code": 0,
            "receipt": privateObject, "orderCode": privateObject, "channel": privateObject,
            "unknown": ["echo": "private-unknown-object", "unrecognizedNumber": 817245]])]) as! [String: Any]
        let originalBBody = originalBData["data"] as! [String: Any]
        expect(originalBBody["event"] as? String == "pay" && originalBBody["code"] as? Int == 0, "JSON data retains original protocol diagnostics")
        expect(originalBBody["receipt"] as? String == "[redacted]" && originalBBody["orderCode"] as? String == "[redacted]" && originalBBody["channel"] as? String == "[redacted]", "JSON data keeps B private objects completely hidden")
        let originalBText = try serialized(originalBData)
        for secret in ["817240", "817241", "817242", "817245", "private-object-sentinel", "private-unknown-object"] {
            expect(!originalBText.contains(secret), "Nested diagnostic-looking data does not bypass private-field or unknown-value redaction")
        }
        let legacyMessage = try errorRecord("AWS Open failed", field: "moodGallerySnuggle")
        expect(legacyMessage["messageHints"] as? [String] == ["unclassified"], "Retired message alias no longer contributes keyword hints")
        print("PASS: \(checks) native transport/privacy assertions; no live backend or biometric sessions used.")
    }
}
