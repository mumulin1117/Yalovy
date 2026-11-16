import Foundation

/// In-process URLProtocol only. This suite never contacts a backend or creates an AWS session.
private final class EnvironmentFixture: URLProtocol {
    enum Stub { case http(Int, Data), failure, pending }
    struct Captured {
        let url: URL?
        let headers: [String: String]
        let body: Data
        let time: TimeInterval
    }
    private static let lock = NSLock()
    private static var queue: [Stub] = []
    private static var requests: [Captured] = []
    static func reset(_ stubs: [Stub]) {
        lock.lock(); defer { lock.unlock() }
        queue = stubs; requests = []
    }
    static var captured: [Captured] {
        lock.lock(); defer { lock.unlock() }
        return requests
    }
    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        var bytes = request.httpBody ?? Data()
        if request.httpBody == nil, let stream = request.httpBodyStream {
            stream.open(); defer { stream.close() }
            var buffer = [UInt8](repeating: 0, count: 4096)
            while stream.hasBytesAvailable {
                let count = stream.read(&buffer, maxLength: buffer.count)
                if count <= 0 { break }
                bytes.append(contentsOf: buffer.prefix(count))
            }
        }
        Self.lock.lock()
        Self.requests.append(.init(url: request.url, headers: request.allHTTPHeaderFields ?? [:],
            body: bytes, time: ProcessInfo.processInfo.systemUptime))
        let stub = Self.queue.isEmpty ? Stub.failure : Self.queue.removeFirst()
        Self.lock.unlock()
        switch stub {
        case .pending: return
        case .failure: client?.urlProtocol(self, didFailWithError: URLError(.notConnectedToInternet))
        case .http(let status, let data):
            let response = HTTPURLResponse(url: request.url!, statusCode: status, httpVersion: nil,
                headerFields: ["Content-Type": "application/json"])!
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        }
    }
    override func stopLoading() {}
}

@main
private struct EnvironmentChecks {
    private static var checks = 0
    private static let test = AnniversaryMemoir.Environment.isDebug
    private static let paths = [
        "open": "/simple3/echo/cinder/mosaic/simplex", "userStatus": "/demo9/drift/canvas/petal",
        "session": "/spark6/simple/fresh", "result": "/calm3/echo/horizon",
        "decline": "/practice5/tundra/simplex/tundra/canvas"
    ]
    private static let requestNames = [
        "appId": "rippleSimplexSample", "appVersion": "amberCinderSandbox", "deviceNo": "trialWhisperBreeze",
        "email": "pebbleCleanPebble", "password": "rippleOpenFriendly", "nickname": "sampleBreezeCinder",
        "birthday": "echoSandboxHarbor", "pushToken": "casualClearPebble", "consent": "friendlyOrbitSpark",
        "verificationId": "amberPebblePetal", "referenceImageId": "mockHorizonGentle", "reason": "gentleMosaicSmall"
    ]
    private static let responseNames = [
        "code": "glowQuietSpark", "message": "meadowWhisperFriendly", "isNewUser": "trialMosaicSandbox",
        "h5Url": "quietSimplexQuiet", "longtoken": "openSimplexHorizon", "verificationId": "amberPebblePetal",
        "status": "freshBreezeClean", "accessMode": "brightFableMini", "sessionId": "smoothSandboxAcorn",
        "region": "canvasStarterMosaic", "identityPoolId": "petalSmallSimplex", "expiresInSeconds": "lumenSparkSandbox"
    ]
    private static func expect(_ condition: @autoclosure () -> Bool, _ label: String) {
        checks += 1
        if !condition() { fatalError("FAILED: " + label) }
    }
    private static func reject(_ operation: () throws -> Void, _ label: String) {
        do { try operation(); fatalError("FAILED: " + label) } catch { checks += 1 }
    }
    private static func rejectAsync(_ operation: () async throws -> Void, _ label: String) async {
        do { try await operation(); fatalError("FAILED: " + label) } catch { checks += 1 }
    }
    private static func json(_ value: Any) throws -> Data {
        try JSONSerialization.data(withJSONObject: value, options: [.sortedKeys])
    }
    private static func object(_ data: Data) throws -> [String: Any] {
        try JSONSerialization.jsonObject(with: data) as! [String: Any]
    }
    private static func equal(_ lhs: [String: Any], _ rhs: [String: Any]) -> Bool {
        NSDictionary(dictionary: lhs).isEqual(to: rhs)
    }
    private static func wire(_ value: [String: Any]) -> [String: Any] {
        guard test else { return value }
        return Dictionary(uniqueKeysWithValues: value.map { (responseNames[$0.key] ?? $0.key, $0.value) })
    }
    private static func waitForRequest() async throws {
        let deadline = ProcessInfo.processInfo.systemUptime + 2
        while EnvironmentFixture.captured.isEmpty, ProcessInfo.processInfo.systemUptime < deadline {
            try await Task.sleep(nanoseconds: 10_000_000)
        }
        expect(!EnvironmentFixture.captured.isEmpty, "fixture receives request")
    }
    private static func privacyChecks() throws {
        let mappings = [AnniversaryMemoir.Registration.headers,
            AnniversaryMemoir.Registration.requestFields, AnniversaryMemoir.Registration.responseFields]
        func names(_ canonical: String) -> Set<String> {
            Set([canonical] + mappings.compactMap { $0[canonical] })
        }
        // A private outer field must hide the whole value, even when nested keys are ordinarily public.
        let nestedPrivate: [String: Any] = ["code": 817233, "status": "PENDING", "expiresInSeconds": 817234,
            "appId": YalovyRegistrationContext.appID, "deep": ["timestamp": 817235, "privateValue": "private-object-value"]]
        var privatePayload: [String: Any] = [:]
        for canonical in ["email", "password", "nickname", "birthday", "deviceNo", "pushToken", "verificationId",
                          "referenceImageId", "sessionId", "identityPoolId", "longtoken"] {
            for name in names(canonical) { privatePayload[name] = nestedPrivate }
        }
        for name in [AnniversaryMemoir.API.Request.receipt, AnniversaryMemoir.API.Request.transactionID,
                     AnniversaryMemoir.API.Request.orderID, "tokenResult", "token", "roomId",
                     "orderCode", "channel", "receipt", "accessToken"] {
            privatePayload[name] = nestedPrivate
        }
        let privateLog = YalovyAPITrace.sanitized(privatePayload) as! [String: Any]
        expect(Set(privateLog.keys) == Set(privatePayload.keys), "redaction preserves original canonical and active alias keys")
        for field in privatePayload.keys {
            expect(privateLog[field] as? String == "[redacted]", "canonical and active alias PII/B credentials hide complete object: " + field)
        }
        let privateText = String(decoding: try json(privateLog), as: UTF8.self)
        for secret in ["817233", "817234", "817235", "private-object-value"] {
            expect(!privateText.contains(secret), "private outer objects cannot expose nested public numbers or states")
        }
        let url = "https://fixture.example/index.html?private-query=private-value#private-fragment"
        let diagnostics: [(String, Any)] = [("code", 503), ("expiresInSeconds", 180), ("status", "PENDING"),
            ("accessMode", "NONE"), ("reason", "USER_CANCELLED"), ("region", "ap-northeast-1"),
            ("appId", YalovyRegistrationContext.appID), ("appVersion", YalovyRegistrationContext.serviceVersion), ("h5Url", url)]
        var publicPayload: [String: Any] = [:]
        for (canonical, value) in diagnostics {
            for field in names(canonical) { publicPayload[field] = value }
        }
        let publicLog = YalovyAPITrace.sanitized(publicPayload) as! [String: Any]
        expect(Set(publicLog.keys) == Set(publicPayload.keys), "public diagnostics keep wire keys without normalizing the log envelope")
        for (canonical, value) in diagnostics {
            for field in names(canonical) {
                if canonical == "h5Url" {
                    expect(publicLog[field] as? String == "https://fixture.example/index.html?redacted#redacted", "canonical and current alias URL remove query and fragment")
                } else {
                    expect(NSDictionary(dictionary: [field: publicLog[field]!]).isEqual(to: [field: value]), "canonical and current alias diagnostics share classification")
                }
            }
        }
        let legacy: [(String, Any)] = [("momentMemoryNotes", 817236), ("trainingTrainingPlaytime", 817237),
            ("napTimeTailMood", "PENDING"), ("playtimeWhiskerDiscover", "NONE"), ("fetchMeetupMemory", "USER_CANCELLED"),
            ("smileFurryMemory", url), ("whiskerCollarOwner", YalovyRegistrationContext.appID),
            ("cornerTreatTreat", YalovyRegistrationContext.appID), ("warmthRoutineMoment", "1.2"),
            ("snuggleFetchSharing", "1.2"), ("feedFriendshipMemory", "ap-northeast-1"),
            ("glowQuietSpark", 817238), ("freshBreezeClean", "PENDING"), ("quietSimplexQuiet", url)]
        let activeAliases = Set(mappings.flatMap { $0.values })
        for (field, value) in legacy where !activeAliases.contains(field) {
            let hidden = YalovyAPITrace.sanitized(value, key: field) as? String
            expect(hidden == (value is String ? "[redacted text]" : "[redacted]"), "inactive/retired aliases are unknown fields rather than public diagnostics")
        }
        let unknown = YalovyAPITrace.sanitized(["unknown": ["note": "private-unknown-value", "nested": ["other": "private-nested-value", "opaqueNumber": 817239]]])
        let unknownText = String(decoding: try json(unknown), as: UTF8.self)
        expect(!unknownText.contains("private-unknown-value") && !unknownText.contains("private-nested-value") && !unknownText.contains("817239"), "unknown objects hide private strings and unknown numbers")
        let bMessage: [String: Any] = ["event": "pay", "orderCode": nestedPrivate, "receipt": nestedPrivate,
            "channel": nestedPrivate, "email": "private-socket-email", "unknown": ["echo": "private-socket-echo"]]
        let dataLog = YalovyAPITrace.sanitized(["data": String(decoding: try json(bMessage), as: UTF8.self)]) as! [String: Any]
        let decoded = dataLog["data"] as! [String: Any]
        expect(decoded["event"] as? String == "pay", "original B data JSON still exposes protocol action")
        expect(decoded["orderCode"] as? String == "[redacted]" && decoded["receipt"] as? String == "[redacted]" && decoded["channel"] as? String == "[redacted]", "decoded B data protects order, receipt and channel objects")
        let dataText = String(decoding: try json(decoded), as: UTF8.self)
        expect(!dataText.contains("817233") && !dataText.contains("private-socket-email") && !dataText.contains("private-socket-echo"), "decoded data never leaks opaque private payloads")
        for field in names("message") {
            let record = YalovyAPITrace.responseRecord(try json([field: "AWS Open failed private-message-echo"]),
                response: HTTPURLResponse(url: YalovyRegistrationService.baseURL, statusCode: 503, httpVersion: nil, headerFields: nil)!, id: "fixture")
            expect(record["messageHints"] as? [String] == ["aws", "open", "failed"], "canonical and active message alias use fixed hints")
            expect((record["body"] as? [String: Any])?[field] as? String == "[redacted text]", "message hint extraction preserves original key and hides text")
        }
        for field in ["moodGallerySnuggle", "meadowWhisperFriendly"] where !activeAliases.contains(field) {
            let record = YalovyAPITrace.responseRecord(try json([field: "AWS Open failed"]),
                response: HTTPURLResponse(url: YalovyRegistrationService.baseURL, statusCode: 503, httpVersion: nil, headerFields: nil)!, id: "fixture")
            expect(record["messageHints"] as? [String] == ["unclassified"], "retired message aliases no longer affect diagnostic hints")
        }
    }
    static func main() async throws {
        let expectedEnvironment = test ? "test" : "normal"
        let expectedBase = test ? "https://getaway.d9venk431vi8tyj0ubz5.shop" : "https://yalovymuse.online"
        let expectedAppID = test ? "12211337" : "39400055"
        let expectedVersion = test ? "1.2" : "1.0.0"
        let identityTokens: [String?] = [nil, "", "push +/&中文"]
        for token in identityTokens {
            let identity = YalovyRegistrationContext(deviceID: "device +/&中文", pushToken: token)
            let push = token.flatMap { $0.isEmpty ? nil : $0 }
            expect(identity.queryItems.map(\.name) == ["appId", "appVersion", "deviceId"] + (push == nil ? [] : ["pushToken"]), "entry Query keeps original key order and optional push token")
            expect(identity.queryItems.compactMap(\.value) == [expectedAppID, expectedVersion, "device +/&中文"] + (push.map { [$0] } ?? []), "entry Query keeps exact identity values")
            expect(identity.canonicalHeaders == ["Content-Type": "application/json", "appId": expectedAppID,
                "appVersion": expectedVersion, "deviceNo": "device +/&中文"], "HTTP identity uses deviceNo and never includes push token")
            expect(identity.bridgeValue["deviceId"] as? String == "device +/&中文" && identity.bridgeValue["deviceNo"] == nil, "H5 context retains deviceId rather than HTTP field name")
            expect(identity.bridgeValue["pushToken"] as? String == push, "H5 context omits only nil or empty push tokens")
            var entry = URLComponents(string: "file:///fixture/RegistrationWelcome/index.html")!
            entry.queryItems = identity.queryItems
            expect(URLComponents(url: entry.url!, resolvingAgainstBaseURL: false)?.queryItems == identity.queryItems, "entry URL round trip preserves special characters and Query order")
        }
        let canonicalPaths = ["open": "/client/face-verification/open", "userStatus": "/client/face-verification/user-status",
            "session": "/client/face-verification/session", "result": "/client/face-verification/result", "decline": "/client/face-verification/decline"]
        for route in YalovyRegistrationRoute.allCases {
            expect(route.path == canonicalPaths[route.rawValue], "shared route prefix preserves each canonical path")
        }
        expect(CommandLine.arguments.last == expectedEnvironment, "runner selects intended source-copy environment")
        expect(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String == "1.2", "real fixture Bundle version")
        expect(AnniversaryMemoir.Registration.environment == expectedEnvironment, "single registration environment")
        expect(YalovyRegistrationContext.appID == expectedAppID, "matching project identity")
        expect(YalovyRegistrationContext.serviceVersion == expectedVersion, "test actual version and normal historical version")
        expect(YalovyRegistrationService.baseURL.absoluteString == expectedBase, "matching registration base URL")
        expect(AnniversaryMemoir.Environment.apiBaseURL.absoluteString == (test ? "https://api.zwwtesttop.top" : "https://yalo.zuid600r.link"), "matching B base URL")
        expect(AnniversaryMemoir.API.bootstrapPath == (test ? "/app/open" : "/yalovy/houette/start"), "matching B ready route")
        expect(AnniversaryMemoir.API.confirmationPath == (test ? "/app/p" : "/yalovy/houette/check"), "matching B receipt route")
        expect(AnniversaryMemoir.Bridge.purchaseSelector == (test ? "event" : "growthAlmanac"), "matching B incoming selector")
        expect(AnniversaryMemoir.Storage.purchaseRecordsKey == (test ? "yalovy.b.purchases.debug" : "yalovy.b.purchases"), "isolated B purchase storage")
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [EnvironmentFixture.self]
        let network = URLSession(configuration: configuration)
        defer { network.invalidateAndCancel() }
        let service = YalovyRegistrationService(context: .init(deviceID: "private-device", pushToken: "private-push"), network: network)
        let context = service.context.bridgeValue
        expect(context["registrationEnvironment"] as? String == expectedEnvironment, "H5 receives selected environment")
        expect(context["appId"] as? String == expectedAppID && context["appVersion"] as? String == expectedVersion, "H5 and native identity agree")
        expect(context["deviceId"] as? String == "private-device" && context["pushToken"] as? String == "private-push", "identity remains stable across environments")
        let bridgePaths = context["paths"] as! [String: String]
        let headers = ["Content-Type": "application/json", "appId": expectedAppID,
            "appVersion": expectedVersion, "deviceNo": "private-device"]
        let opaque: [String: Any] = ["email": "nested-email", "pebbleCleanPebble": "nested-alias",
            "password": "nested-password", "code": 99, "glowQuietSpark": 98, "nested": ["status": "custom"]]
        let raw = Data(" { \"password\" : \"private-password\", \"email\":\"private-email@example.com\", \"unknown\":{\"password\":\"nested-secret\"} }\n".utf8)
        for route in YalovyRegistrationRoute.allCases {
            let request = try service.request(route, body: raw, headers: headers)
            expect(route.path.hasPrefix("/client/face-verification/"), "canonical H5 route unchanged")
            expect(bridgePaths[route.rawValue] == route.path, "H5 context keeps canonical paths")
            expect(request.url?.absoluteString == expectedBase + (test ? paths[route.rawValue]! : route.path), "five matching network routes")
            expect(request.httpMethod == "POST" && request.timeoutInterval == 20, "bounded existing POST transport")
            let identityNames = test ? ["calmDemoQuiet", "nexusPlainFable", "horizonSimpleFriendly"] : ["appId", "appVersion", "deviceNo"]
            for (name, value) in zip(identityNames, [expectedAppID, expectedVersion, "private-device"]) {
                expect(request.value(forHTTPHeaderField: name) == value, "matching wire identity header")
            }
            expect(request.value(forHTTPHeaderField: test ? "appId" : "calmDemoQuiet") == nil, "no mixed identity headers")
            if test {
                let body = try object(request.httpBody!)
                expect(body["pebbleCleanPebble"] as? String == "private-email@example.com" && body["email"] == nil, "wire email alias only")
                expect((body["rippleOpenFriendly"] == nil) == [.open, .userStatus].contains(route), "only login Open and user-status omit password")
                expect(equal(body["unknown"] as! [String: Any], ["password": "nested-secret"]), "unknown request object remains opaque")
            } else {
                expect(request.httpBody == raw, "normal preserves exact JSON bytes and password")
            }
        }
        let allFields: [String: Any] = ["appId": expectedAppID, "appVersion": expectedVersion, "deviceNo": "private-device",
            "email": "private-email@example.com", "password": "private-password", "nickname": "private-name",
            "birthday": "1999-12-25", "pushToken": "private-push", "consent": true,
            "verificationId": "private-verification", "referenceImageId": "private-image", "reason": "USER_CANCELLED", "unknown": opaque]
        let resultRequest = try service.request(.result, body: json(allFields))
        let resultBody = try object(resultRequest.httpBody!)
        for (key, value) in allFields {
            let target = test ? requestNames[key] ?? key : key
            expect(NSDictionary(dictionary: [target: resultBody[target]!]).isEqual(to: [target: value]), "complete request mapping including Result password")
        }
        expect(equal(resultBody["unknown"] as! [String: Any], opaque), "nested canonical and alias keys unchanged")
        for route in [YalovyRegistrationRoute.open, .userStatus] {
            let mixed = try json(["email": "one@example.com", "pebbleCleanPebble": "two@example.com"])
            if test { reject({ _ = try service.request(route, body: mixed) }, "reject aliased or ambiguous request input") }
            else {
                let unchanged = try service.request(route, body: mixed)
                expect(unchanged.httpBody == mixed, "normal unknown alias bytes untouched")
            }
        }
        var aliasHeaders = headers; aliasHeaders["calmDemoQuiet"] = expectedAppID
        reject({ _ = try service.request(.open, body: raw, headers: aliasHeaders) }, "H5 cannot inject wire-alias headers")
        var wrong = headers; wrong["appId"] = "other-project"
        reject({ _ = try service.request(.open, body: raw, headers: wrong) }, "environment identity mismatch rejected")
        let token: [String: Any] = ["keyName": "private-key", "nonce": "private-nonce", "mac": "private-mac",
            "capability": "{\"channel\":[\"subscribe\"]}", "timestamp": 123, "email": "private-nested-email",
            "glowQuietSpark": 999, "nested": opaque]
        let successful: [String: Any] = ["code": 0, "message": "ok", "isNewUser": false,
            "h5Url": "https://fixture.example/index.html?token=private-url#private-fragment", "longtoken": token, "unknown": opaque]
        EnvironmentFixture.reset([.http(200, try json(wire(successful)))])
        let reply = try await service.send(.open, body: raw)
        expect(reply.succeeded && equal(reply.body, successful), "successful wire envelope restored for H5")
        expect(equal(reply.body["longtoken"] as! [String: Any], token), "signed longtoken is entirely opaque")
        expect(equal(YalovyRegistrationDestination(reply: reply)!.credential!, token), "business connection receives exact credential")
        let session: [String: Any] = ["code": 0, "message": "ok", "verificationId": "private-verification", "status": "ACTION_REQUIRED",
            "accessMode": "NONE", "sessionId": "private-aws-session", "region": "ap-northeast-1", "identityPoolId": "private-pool", "expiresInSeconds": 180]
        EnvironmentFixture.reset([.http(200, try json(wire(session)))])
        let sessionReply = try await service.send(.session, body: json(["consent": true]))
        expect(equal(sessionReply.body, session), "session aliases restored without changing AWS values")
        if test {
            EnvironmentFixture.reset([.http(200, try json(["glowQuietSpark": 0, "code": 0, "meadowWhisperFriendly": "ok"]))])
            await rejectAsync({ _ = try await service.send(.userStatus, body: raw) }, "ambiguous response aliases rejected")
        }
        EnvironmentFixture.reset([.http(503, try json(wire(["code": 503, "message": "AWS Open failed private-email@example.com"])))])
        let errorReply = try await service.send(.open, body: raw)
        expect(errorReply.status == 503 && errorReply.body["code"] as? Int == 503 && !errorReply.succeeded, "HTTP and business error preserved")
        expect(errorReply.body["message"] as? String == "AWS Open failed private-email@example.com", "H5 receives original error text")
        EnvironmentFixture.reset([.http(503, Data("private-server-text".utf8))])
        let fallback = try await service.send(.open, body: raw)
        expect(fallback.body["code"] as? Int == 503 && !String(describing: fallback.body).contains("private-server-text"), "non-JSON HTTP error controlled")
        EnvironmentFixture.reset([.http(200, Data("not-json".utf8))])
        await rejectAsync({ _ = try await service.send(.open, body: raw) }, "invalid successful envelope rejected")
        let nullToken = YalovyRegistrationReply(status: 200, body: ["code": 0, "h5Url": "https://fixture.example", "longtoken": NSNull()])
        expect(YalovyRegistrationDestination(reply: nullToken)?.credential == nil, "null token never creates credentials")
        EnvironmentFixture.reset([.failure, .http(200, try json(wire(successful)))])
        let recovered = try await service.sendOpen()
        expect(recovered.succeeded, "Open retries failed transport to mapped success")
        let retried = EnvironmentFixture.captured
        expect(retried.count == 2 && retried[1].time - retried[0].time >= 1.45, "Open keeps 1.5-second retry interval")
        let firstBody = try object(retried[0].body)
        let secondBody = try object(retried[1].body)
        expect(retried[0].url == retried[1].url && equal(firstBody, secondBody), "retry keeps environment and body identity")
        let startup = try object(retried[0].body)
        expect(startup[test ? "casualClearPebble" : "pushToken"] as? String == "private-push" && startup.count == 1, "startup only carries this request push token")
        for stub in [EnvironmentFixture.Stub.http(503, try json(wire(["code": 503, "message": "failed"]))), .pending] {
            EnvironmentFixture.reset([stub])
            let task = Task { try await service.sendOpen() }
            try await waitForRequest()
            try await Task.sleep(nanoseconds: 30_000_000)
            let start = ProcessInfo.processInfo.systemUptime
            task.cancel()
            do { _ = try await task.value; fatalError("FAILED: cancelled Open") }
            catch { expect(error is CancellationError, "cancellation propagates during retry and request") }
            expect(ProcessInfo.processInfo.systemUptime - start < 1, "cancellation is prompt")
            try await Task.sleep(nanoseconds: 1_550_000_000)
            expect(EnvironmentFixture.captured.count == 1, "cancelled Open never retries")
        }
        let requestRecord = YalovyAPITrace.requestRecord(resultRequest, service: "fixture", id: "fixture")
        let requestLog = String(decoding: try json(requestRecord), as: UTF8.self)
        let responseLog = String(decoding: try json(YalovyAPITrace.responseRecord(try json(wire(successful)),
            response: HTTPURLResponse(url: resultRequest.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!, id: "fixture")), as: UTF8.self)
        for secret in ["private-device", "private-push", "private-password", "private-email@example.com", "private-name", "1999-12-25",
                       "private-verification", "private-image", "private-key", "private-nonce", "private-mac", "private-url", "private-fragment", "nested-password"] {
            expect(!requestLog.contains(secret) && !responseLog.contains(secret), "both environment logs redact private values")
        }
        expect(requestLog.contains(expectedAppID) && requestLog.contains(expectedVersion), "selected app/version remain diagnostic")
        expect((requestRecord["url"] as? String)?.contains(test ? paths["result"]! : YalovyRegistrationRoute.result.path) == true, "selected network path remains diagnostic")
        let errorLog = YalovyAPITrace.responseRecord(try json(wire(["code": 503, "message": "AWS Open failed private-email@example.com"])),
            response: HTTPURLResponse(url: resultRequest.url!, statusCode: 503, httpVersion: nil, headerFields: nil)!, id: "fixture")
        expect(errorLog["messageHints"] as? [String] == ["aws", "open", "failed"], "test and normal errors retain only fixed diagnostic hints")
        try privacyChecks()
        print("PASS: \(checks) \(expectedEnvironment) environment assertions; source copies, fixture HTTP only.")
    }
}
