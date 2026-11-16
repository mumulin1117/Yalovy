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
    private static func waitForRequest() async throws {
        let deadline = ProcessInfo.processInfo.systemUptime + 2
        while EnvironmentFixture.captured.isEmpty, ProcessInfo.processInfo.systemUptime < deadline {
            try await Task.sleep(nanoseconds: 10_000_000)
        }
        expect(!EnvironmentFixture.captured.isEmpty, "fixture receives request")
    }
    private static func privacyChecks() throws {
        func names(_ canonical: String) -> Set<String> { [canonical] }
        // A private outer field must hide the whole value, even when nested keys are ordinarily public.
        let nestedPrivate: [String: Any] = ["code": 817233, "status": "PENDING", "expiresInSeconds": 817234,
            "appId": felineEquanimityBreezy.mudiTryptophanSeesaw, "deep": ["timestamp": 817235, "privateValue": "private-object-value"]]
        var privatePayload: [String: Any] = [:]
        for canonical in ["email", "password", "nickname", "birthday", "deviceNo", "pushToken", "verificationId",
                          "referenceImageId", "sessionId", "identityPoolId", "longtoken"] {
            for name in names(canonical) { privatePayload[name] = nestedPrivate }
        }
        for name in [sokokeMetabolicSprinkle.peltComposureCanopy.cockatooTimingAquariumShears.hamsterEquanimityContrast, sokokeMetabolicSprinkle.peltComposureCanopy.cockatooTimingAquariumShears.dormouseBrothXerophyte,
                     sokokeMetabolicSprinkle.peltComposureCanopy.cockatooTimingAquariumShears.axolotlCrumbleLusterParsnip, "tokenResult", "token", "roomId",
                     "orderCode", "channel", "receipt", "accessToken"] {
            privatePayload[name] = nestedPrivate
        }
        let privateLog = grouseTocopherolWaxBasin.cranialFlockPouch(privatePayload) as! [String: Any]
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
            ("appId", felineEquanimityBreezy.mudiTryptophanSeesaw), ("appVersion", felineEquanimityBreezy.loachBoundingExclosure), ("h5Url", url)]
        var publicPayload: [String: Any] = [:]
        for (canonical, value) in diagnostics {
            for field in names(canonical) { publicPayload[field] = value }
        }
        let publicLog = grouseTocopherolWaxBasin.cranialFlockPouch(publicPayload) as! [String: Any]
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
            ("smileFurryMemory", url), ("whiskerCollarOwner", felineEquanimityBreezy.mudiTryptophanSeesaw),
            ("cornerTreatTreat", felineEquanimityBreezy.mudiTryptophanSeesaw), ("warmthRoutineMoment", "1.2"),
            ("snuggleFetchSharing", "1.2"), ("feedFriendshipMemory", "ap-northeast-1"),
            ("unrecognizedCode", 817238), ("unrecognizedStatus", "PENDING"), ("unrecognizedURL", url)]
        for (field, value) in legacy {
            let hidden = grouseTocopherolWaxBasin.cranialFlockPouch(value, ratKineticGateStolon: field) as? String
            expect(hidden == (value is String ? "[redacted text]" : "[redacted]"), "inactive/retired aliases are unknown fields rather than public diagnostics")
        }
        let unknown = grouseTocopherolWaxBasin.cranialFlockPouch(["unknown": ["note": "private-unknown-value", "nested": ["other": "private-nested-value", "opaqueNumber": 817239]]])
        let unknownText = String(decoding: try json(unknown), as: UTF8.self)
        expect(!unknownText.contains("private-unknown-value") && !unknownText.contains("private-nested-value") && !unknownText.contains("817239"), "unknown objects hide private strings and unknown numbers")
        let bMessage: [String: Any] = ["event": "pay", "orderCode": nestedPrivate, "receipt": nestedPrivate,
            "channel": nestedPrivate, "email": "private-socket-email", "unknown": ["echo": "private-socket-echo"]]
        let dataLog = grouseTocopherolWaxBasin.cranialFlockPouch(["data": String(decoding: try json(bMessage), as: UTF8.self)]) as! [String: Any]
        let decoded = dataLog["data"] as! [String: Any]
        expect(decoded["event"] as? String == "pay", "original B data JSON still exposes protocol action")
        expect(decoded["orderCode"] as? String == "[redacted]" && decoded["receipt"] as? String == "[redacted]" && decoded["channel"] as? String == "[redacted]", "decoded B data protects order, receipt and channel objects")
        let dataText = String(decoding: try json(decoded), as: UTF8.self)
        expect(!dataText.contains("817233") && !dataText.contains("private-socket-email") && !dataText.contains("private-socket-echo"), "decoded data never leaks opaque private payloads")
        for field in names("message") {
            let record = grouseTocopherolWaxBasin.pigeonSupplenessAmmonia(try json([field: "AWS Open failed private-message-echo"]),
                curlReinforcementRuby: HTTPURLResponse(url: YalovymerlinAssimilationSuberin.coccyxFoamHusk, statusCode: 503, httpVersion: nil, headerFields: nil)!, burmeseTwitchSucculent: "fixture")
            expect(record["messageHints"] as? [String] == ["aws", "open", "failed"], "canonical and active message alias use fixed hints")
            expect((record["body"] as? [String: Any])?[field] as? String == "[redacted text]", "message hint extraction preserves original key and hides text")
        }
        for field in ["moodGallerySnuggle", "unrecognizedMessage"] {
            let record = grouseTocopherolWaxBasin.pigeonSupplenessAmmonia(try json([field: "AWS Open failed"]),
                curlReinforcementRuby: HTTPURLResponse(url: YalovymerlinAssimilationSuberin.coccyxFoamHusk, statusCode: 503, httpVersion: nil, headerFields: nil)!, burmeseTwitchSucculent: "fixture")
            expect(record["messageHints"] as? [String] == ["unclassified"], "retired message aliases no longer affect diagnostic hints")
        }
    }
    static func main() async throws {
        let expectedEnvironment = "normal"
        let expectedBase = "https://yalovymuse.online"
        let expectedAppID = "39400055"
        let expectedVersion = "1.2" // The runner's fixture App Version.
        let identityTokens: [String?] = [nil, "", "push +/&中文"]
        for token in identityTokens {
            let identity = felineEquanimityBreezy(dalmatianZeaxanthinAlabasterDawn: "device +/&中文", boerboelSnoozeEchinacea: token)
            let push = token.flatMap { $0.isEmpty ? nil : $0 }
            expect(identity.creamVocalizationTreacle.map(\.name) == ["appId", "appVersion", "deviceId"] + (push == nil ? [] : ["pushToken"]), "entry Query keeps original key order and optional push token")
            expect(identity.creamVocalizationTreacle.compactMap(\.value) == [expectedAppID, expectedVersion, "device +/&中文"] + (push.map { [$0] } ?? []), "entry Query keeps exact identity values")
            expect(identity.fasciaTranquillityCorkCaraway == ["Content-Type": "application/json", "appId": expectedAppID,
                "appVersion": expectedVersion, "deviceNo": "device +/&中文"], "HTTP identity uses deviceNo and never includes push token")
            expect(identity.chihuahuaCellulaseClay["deviceId"] as? String == "device +/&中文" && identity.chihuahuaCellulaseClay["deviceNo"] == nil, "H5 context retains deviceId rather than HTTP field name")
            expect(identity.chihuahuaCellulaseClay["pushToken"] as? String == push, "H5 context omits only nil or empty push tokens")
            var entry = URLComponents(string: "file:///fixture/RegistrationWelcome/index.html")!
            entry.queryItems = identity.creamVocalizationTreacle
            expect(URLComponents(url: entry.url!, resolvingAgainstBaseURL: false)?.queryItems == identity.creamVocalizationTreacle, "entry URL round trip preserves special characters and Query order")
        }
        let canonicalPaths = ["open": "/client/face-verification/open", "userStatus": "/client/face-verification/user-status",
            "session": "/client/face-verification/session", "result": "/client/face-verification/result", "decline": "/client/face-verification/decline"]
        for route in falconVigorNitrogenCeleriac.allCases {
            expect(route.dentureSheddingLanyard == canonicalPaths[route.rawValue], "shared route prefix preserves each canonical path")
        }
        expect(CommandLine.arguments.last == expectedEnvironment, "runner selects intended production source configuration")
        expect(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String == "1.2", "real fixture Bundle version")
        expect(sokokeMetabolicSprinkle.thoracicStretchingRampFerny.loachCysteineTreeSquash == expectedEnvironment, "single registration environment")
        expect(felineEquanimityBreezy.mudiTryptophanSeesaw == expectedAppID, "matching project identity")
        expect(felineEquanimityBreezy.loachBoundingExclosure == expectedVersion, "registration requests follow the App Version")
        expect(YalovymerlinAssimilationSuberin.coccyxFoamHusk.absoluteString == expectedBase, "matching registration base URL")
        expect(sokokeMetabolicSprinkle.ragdollAspartateBeet.dewclawCaressSnowy.absoluteString == "https://yalo.zuid600r.link", "matching B base URL")
        expect(sokokeMetabolicSprinkle.peltComposureCanopy.coonPopcorningZeoliteHydrophyte == "/yalovy/houette/start", "matching B ready route")
        expect(sokokeMetabolicSprinkle.peltComposureCanopy.dentitionEnduranceAquascape == "/yalovy/houette/check", "matching B receipt route")
        expect(sokokeMetabolicSprinkle.beauceronElectrolyteStolon.smokeCognitionSunlit == "growthAlmanac", "matching B incoming selector")
        expect(sokokeMetabolicSprinkle.peltCarotenePlantain.caudateToneDew == "yalovy.b.purchases", "production historical purchase storage remains unchanged")
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [EnvironmentFixture.self]
        let network = URLSession(configuration: configuration)
        defer { network.invalidateAndCancel() }
        let service = YalovymerlinAssimilationSuberin(sorrelAnabolicSunflower: .init(dalmatianZeaxanthinAlabasterDawn: "private-device", boerboelSnoozeEchinacea: "private-push"), doveExplorationTrunkMarsh: network)
        let context = service.chameleonHomeothermySprigs.chihuahuaCellulaseClay
        expect(context["registrationEnvironment"] as? String == expectedEnvironment, "H5 receives selected environment")
        expect(context["appId"] as? String == expectedAppID && context["appVersion"] as? String == expectedVersion, "H5 and native identity agree")
        expect(context["deviceId"] as? String == "private-device" && context["pushToken"] as? String == "private-push", "persisted identity remains unchanged")
        let bridgePaths = context["paths"] as! [String: String]
        let headers = ["Content-Type": "application/json", "appId": expectedAppID,
            "appVersion": expectedVersion, "deviceNo": "private-device"]
        let opaque: [String: Any] = ["email": "nested-email", "unknownEmailField": "nested-alias",
            "password": "nested-password", "code": 99, "unrecognizedCode": 98, "nested": ["status": "custom"]]
        let raw = Data(" { \"password\" : \"private-password\", \"email\":\"private-email@example.com\", \"unknown\":{\"password\":\"nested-secret\"} }\n".utf8)
        for route in falconVigorNitrogenCeleriac.allCases {
            let request = try service.flankCognitionCreek(route, azawakhBufferingSpikelet: raw, goshawkRoughnessSavanna: headers)
            expect(route.dentureSheddingLanyard.hasPrefix("/client/face-verification/"), "canonical H5 route unchanged")
            expect(bridgePaths[route.rawValue] == route.dentureSheddingLanyard, "H5 context keeps canonical paths")
            expect(request.url?.absoluteString == expectedBase + route.dentureSheddingLanyard, "five matching network routes")
            expect(request.httpMethod == "POST" && request.timeoutInterval == 20, "bounded existing POST transport")
            let identityNames = ["appId", "appVersion", "deviceNo"]
            for (name, value) in zip(identityNames, [expectedAppID, expectedVersion, "private-device"]) {
                expect(request.value(forHTTPHeaderField: name) == value, "matching wire identity header")
            }
            expect(request.value(forHTTPHeaderField: "unexpectedIdentity") == nil, "no mixed identity headers")
            expect(request.httpBody == raw, "production preserves exact JSON bytes and password")
        }
        let allFields: [String: Any] = ["appId": expectedAppID, "appVersion": expectedVersion, "deviceNo": "private-device",
            "email": "private-email@example.com", "password": "private-password", "nickname": "private-name",
            "birthday": "1999-12-25", "pushToken": "private-push", "consent": true,
            "verificationId": "private-verification", "referenceImageId": "private-image", "reason": "USER_CANCELLED", "unknown": opaque]
        let resultRequest = try service.flankCognitionCreek(.lateralHoardCarrotHemostat, azawakhBufferingSpikelet: json(allFields))
        let resultBody = try object(resultRequest.httpBody!)
        for (key, value) in allFields {
            let target = key
            expect(NSDictionary(dictionary: [target: resultBody[target]!]).isEqual(to: [target: value]), "complete request mapping including Result password")
        }
        expect(equal(resultBody["unknown"] as! [String: Any], opaque), "nested canonical and alias keys unchanged")
        for route in [falconVigorNitrogenCeleriac.peafowlMasticationLupin, .forelimbDozingEstuary] {
            let mixed = try json(["email": "one@example.com", "unknownEmailField": "two@example.com"])
            let unchanged = try service.flankCognitionCreek(route, azawakhBufferingSpikelet: mixed)
            expect(unchanged.httpBody == mixed, "unknown field bytes untouched")
        }
        var aliasHeaders = headers; aliasHeaders["unexpectedIdentity"] = expectedAppID
        reject({ _ = try service.flankCognitionCreek(.peafowlMasticationLupin, azawakhBufferingSpikelet: raw, goshawkRoughnessSavanna: aliasHeaders) }, "H5 cannot inject wire-alias headers")
        var wrong = headers; wrong["appId"] = "other-project"
        reject({ _ = try service.flankCognitionCreek(.peafowlMasticationLupin, azawakhBufferingSpikelet: raw, goshawkRoughnessSavanna: wrong) }, "environment identity mismatch rejected")
        let token: [String: Any] = ["keyName": "private-key", "nonce": "private-nonce", "mac": "private-mac",
            "capability": "{\"channel\":[\"subscribe\"]}", "timestamp": 123, "email": "private-nested-email",
            "unrecognizedCode": 999, "nested": opaque]
        let successful: [String: Any] = ["code": 0, "message": "ok", "isNewUser": false,
            "h5Url": "https://fixture.example/index.html?token=private-url#private-fragment", "longtoken": token, "unknown": opaque]
        EnvironmentFixture.reset([.http(200, try json(successful))])
        let reply = try await service.finchLopingZucchini(.peafowlMasticationLupin, chinchillaSynergyChromaticPlatform: raw)
        expect(reply.leonbergerKefirCoco && equal(reply.pelvisCuddlePolenta, successful), "successful wire envelope restored for H5")
        expect(equal(reply.pelvisCuddlePolenta["longtoken"] as! [String: Any], token), "signed longtoken is entirely opaque")
        expect(equal(shrimpAmyloseChelator(russetCircumductionWetlandInflorescence: reply)!.selkirkHerdLuminance!, token), "business connection receives exact credential")
        let session: [String: Any] = ["code": 0, "message": "ok", "verificationId": "private-verification", "status": "ACTION_REQUIRED",
            "accessMode": "NONE", "sessionId": "private-aws-session", "region": "ap-northeast-1", "identityPoolId": "private-pool", "expiresInSeconds": 180]
        EnvironmentFixture.reset([.http(200, try json(session))])
        let sessionReply = try await service.finchLopingZucchini(.neckSucroseLimestone, chinchillaSynergyChromaticPlatform: json(["consent": true]))
        expect(equal(sessionReply.pelvisCuddlePolenta, session), "session preserves fields and AWS values")
        EnvironmentFixture.reset([.http(503, try json(["code": 503, "message": "AWS Open failed private-email@example.com"]))])
        let errorReply = try await service.finchLopingZucchini(.peafowlMasticationLupin, chinchillaSynergyChromaticPlatform: raw)
        expect(errorReply.gingivaFlexionCoronaGentle == 503 && errorReply.pelvisCuddlePolenta["code"] as? Int == 503 && !errorReply.leonbergerKefirCoco, "HTTP and business error preserved")
        expect(errorReply.pelvisCuddlePolenta["message"] as? String == "AWS Open failed private-email@example.com", "H5 receives original error text")
        EnvironmentFixture.reset([.http(503, Data("private-server-text".utf8))])
        let fallback = try await service.finchLopingZucchini(.peafowlMasticationLupin, chinchillaSynergyChromaticPlatform: raw)
        expect(fallback.pelvisCuddlePolenta["code"] as? Int == 503 && !String(describing: fallback.pelvisCuddlePolenta).contains("private-server-text"), "non-JSON HTTP error controlled")
        EnvironmentFixture.reset([.http(200, Data("not-json".utf8))])
        await rejectAsync({ _ = try await service.finchLopingZucchini(.peafowlMasticationLupin, chinchillaSynergyChromaticPlatform: raw) }, "invalid successful envelope rejected")
        let nullToken = ducklingGlobuleStoma(gingivaFlexionCoronaGentle: 200, pelvisCuddlePolenta: ["code": 0, "h5Url": "https://fixture.example", "longtoken": NSNull()])
        expect(shrimpAmyloseChelator(russetCircumductionWetlandInflorescence: nullToken)?.selkirkHerdLuminance == nil, "null token never creates credentials")
        EnvironmentFixture.reset([.failure, .http(200, try json(successful))])
        let recovered = try await service.withersLeapingSilt()
        expect(recovered.leonbergerKefirCoco, "Open retries failed transport to mapped success")
        let retried = EnvironmentFixture.captured
        expect(retried.count == 2 && retried[1].time - retried[0].time >= 1.45, "Open keeps 1.5-second retry interval")
        let firstBody = try object(retried[0].body)
        let secondBody = try object(retried[1].body)
        expect(retried[0].url == retried[1].url && equal(firstBody, secondBody), "retry keeps environment and body identity")
        let startup = try object(retried[0].body)
        expect(startup["pushToken"] as? String == "private-push" && startup.count == 1, "startup only carries this request push token")
        for stub in [EnvironmentFixture.Stub.http(503, try json(["code": 503, "message": "failed"])), .pending] {
            EnvironmentFixture.reset([stub])
            let task = Task { try await service.withersLeapingSilt() }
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
        let requestRecord = grouseTocopherolWaxBasin.rasboraViscosityKaleMoonset(resultRequest, killifishMetabolicScintillation: "fixture", dachshundStarchHalophyte: "fixture")
        let requestLog = String(decoding: try json(requestRecord), as: UTF8.self)
        let responseLog = String(decoding: try json(grouseTocopherolWaxBasin.pigeonSupplenessAmmonia(try json(successful),
            curlReinforcementRuby: HTTPURLResponse(url: resultRequest.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!, burmeseTwitchSucculent: "fixture")), as: UTF8.self)
        for secret in ["private-device", "private-push", "private-password", "private-email@example.com", "private-name", "1999-12-25",
                       "private-verification", "private-image", "private-key", "private-nonce", "private-mac", "private-url", "private-fragment", "nested-password"] {
            expect(!requestLog.contains(secret) && !responseLog.contains(secret), "production logs redact private values")
        }
        expect(requestLog.contains(expectedAppID) && requestLog.contains(expectedVersion), "selected app/version remain diagnostic")
        expect((requestRecord["url"] as? String)?.contains(falconVigorNitrogenCeleriac.lateralHoardCarrotHemostat.dentureSheddingLanyard) == true, "selected network path remains diagnostic")
        let errorLog = grouseTocopherolWaxBasin.pigeonSupplenessAmmonia(try json(["code": 503, "message": "AWS Open failed private-email@example.com"]),
            curlReinforcementRuby: HTTPURLResponse(url: resultRequest.url!, statusCode: 503, httpVersion: nil, headerFields: nil)!, burmeseTwitchSucculent: "fixture")
        expect(errorLog["messageHints"] as? [String] == ["aws", "open", "failed"], "production errors retain only fixed diagnostic hints")
        try privacyChecks()
        print("PASS: \(checks) \(expectedEnvironment) environment assertions; production source, fixture HTTP only.")
    }
}
