import Foundation
import CoreFoundation

/// One trace format for HTTP and business sockets. Unknown payload fields are private by default.
enum YalovyAPITrace {
    private static let privateFields: Set<String> = [
        "authorization", "cookie", "set-cookie", "password", "cuddlediscoverplayful",
        "email", "treatwalkowner", "nickname", "charmtinymoment", "birthday", "companionscharmfeed",
        "deviceno", "deviceid", "napownertraining", "pushtoken",
        "cornerbuddytraining", "ownertailgrooming", "receipt", "payload", "transactionid", "callbackresult",
        "orderid", "ordercode", "longtoken", "sweetcompanionsmood", "tokenresult", "token", "accesstoken",
        "keyname", "mac", "nonce", "capability", "clientid", "channel", "connectionid", "connectionkey",
        "verificationid", "circlecornerfurry", "reportid", "gallerymeetupgentle", "whiskercompanionscozy",
        "referenceimageid", "circlecuriousplayful", "imageid", "playtimecompanionsseasonal",
        "sessionid", "pawplaytimecorner", "identitypoolid", "cozysharingcircle", "cuddleroutinediscover",
        "pebblecleanpebble", "rippleopenfriendly", "samplebreezecinder", "echosandboxharbor",
        "horizonsimplefriendly", "trialwhisperbreeze", "casualclearpebble", "plainlumenbasic",
        "opensimplexhorizon", "amberpebblepetal", "mockhorizongentle", "smoothsandboxacorn", "petalsmallsimplex"
    ]
    private static let publicNumbers: Set<String> = [
        "code", "momentmemorynotes", "action", "statuscode", "expires", "expiresinseconds",
        "trainingtrainingplaytime", "acceptedcount", "walkfriendshiptreat", "timestamp", "ttl", "version",
        "count", "bytes", "msgserial", "connectionserial", "glowquietspark", "lumensparksandbox"
    ]
    private static let publicStates: Set<String> = [
        "ACTION_REQUIRED", "ALREADY_VERIFIED", "PENDING", "VERIFIED", "FAILED", "REJECTED", "NONE", "FULL", "LIMITED",
        "PRIVACY_CONCERN", "CAMERA_UNAVAILABLE", "USER_CANCELLED", "pay", "logout", "openBrowser", "payResult",
        "linkSuccessMessage", "nativeOpenState", "verified", "cancelled", "failed", "pending", "success", "error",
        "continue", "acknowledge", "yalovy-welcome", "yalovy-community-rules", "native", "json", "base64", "utf-8"
    ]
    private static let messageHintVocabulary: [(String, [String])] = [
        ("aws", ["aws", "amazon", "rekognition"]), ("liveness", ["liveness"]),
        ("permission", ["permission", "access denied", "accessdenied", "accessdeniedexception", "not authorized", "notauthorizedexception", "unauthorized", "forbidden"]),
        ("upstream", ["upstream"]), ("third_party", ["thirdparty", "third party"]), ("downstream", ["downstream"]),
        ("open", ["open"]), ("failed", ["failed", "failure"]), ("delivery", ["delivery", "deliver"]),
        ("cache", ["cache", "redis"]), ("expired", ["expired", "expiredtoken", "expiredtokenexception"]),
        ("session_not_found", ["sessionnotfound", "sessionnotfoundexception", "session not found"]),
        ("timeout", ["timeout", "timeoutexception", "timed out"]), ("image", ["image", "images"]),
        ("object_storage", ["s3", "oss"]), ("token", ["token", "tokens"]), ("invalid", ["invalid"]),
        ("response", ["response"]), ("missing", ["missing"]), ("configuration", ["configuration", "config"])
    ]

    @discardableResult
    static func begin(_ request: URLRequest, service: String) -> String {
        let id = UUID().uuidString
        emit(requestRecord(request, service: service, id: id))
        return id
    }

    static func receive(_ data: Data, response: URLResponse, id: String) {
        emit(responseRecord(data, response: response, id: id))
    }

    static func fail(_ error: Error, id: String) {
        let value = error as NSError
        // localizedDescription/userInfo can contain signed URLs or private server text.
        emit(["event": "failure", "id": id, "errorType": String(reflecting: type(of: error)),
              "errorDomain": value.domain, "errorCode": value.code])
    }

    static func socket(_ event: String, id: String, url: URL? = nil, payload: Any? = nil) {
        var record: [String: Any] = ["event": event, "service": "business-websocket", "id": id]
        if let url { record["url"] = safeURL(url) }
        if let payload { record["body"] = sanitized(payload) }
        emit(record)
    }

    static func h5(_ event: String, id: String, url: URL?, method: String, status: Int?, bytes: Int?) {
        var record: [String: Any] = ["event": "h5-" + event, "service": "registration-h5", "id": id, "method": method]
        if let url, ["https", "http"].contains(url.scheme?.lowercased() ?? "") { record["url"] = safeURL(url) }
        if let status, (0...599).contains(status) { record["status"] = status }
        if let bytes, bytes >= 0 { record["bytes"] = bytes }
        record["body"] = "[SDK body omitted]"
        emit(record)
    }

    static func requestRecord(_ request: URLRequest, service: String, id: String) -> [String: Any] {
        var record: [String: Any] = ["event": "request", "service": service, "id": id,
                                   "method": request.httpMethod ?? "GET",
                                   "headers": sanitized(request.allHTTPHeaderFields ?? [:])]
        if let url = request.url { record["url"] = safeURL(url) }
        if let body = request.httpBody { record["body"] = bodyRecord(body, contentType: request.value(forHTTPHeaderField: "Content-Type")) }
        return record
    }

    static func responseRecord(_ data: Data, response: URLResponse, id: String) -> [String: Any] {
        var record: [String: Any] = ["event": "response", "id": id, "bytes": data.count]
        if let response = response as? HTTPURLResponse {
            record["status"] = response.statusCode
            record["headers"] = sanitized(response.allHeaderFields.reduce(into: [String: Any]()) { $0[String(describing: $1.key)] = $1.value })
            record["body"] = bodyRecord(data, contentType: response.value(forHTTPHeaderField: "Content-Type"))
            if response.statusCode >= 400 { record["messageHints"] = messageHints(data) }
        } else { record["body"] = "[non-HTTP body omitted]" }
        return record
    }

    private static func messageHints(_ data: Data) -> [String] {
        guard data.count <= 2 * 1024 * 1024,
              let body = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
              let message = (body["moodGallerySnuggle"] ?? body["message"] ?? body["meadowWhisperFriendly"]) as? String,
              message.utf8.count <= 4096 else { return ["unclassified"] }
        let words = message.lowercased().components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }.joined(separator: " ")
        let padded = " " + words + " "
        // Fixed keyword presence only: never the raw message, an error cause, or an authentication verdict.
        let hints = messageHintVocabulary.compactMap { label, terms in
            terms.contains(where: { padded.contains(" " + $0 + " ") }) ? label : nil
        }
        return hints.isEmpty ? ["unclassified"] : hints
    }

    static func sanitized(_ value: Any, key: String = "", depth: Int = 0) -> Any {
        let field = key.lowercased()
        guard !privateFields.contains(field), !field.contains("password"), !field.contains("token"),
              !field.contains("secret"), !field.contains("receipt"), !field.contains("photo"), !field.contains("faceimage") else {
            return "[redacted]"
        }
        guard depth < 7 else { return "[nested body omitted]" }
        if value is NSNull { return NSNull() }
        if let object = value as? [String: Any] {
            var safe: [String: Any] = [:]
            for name in object.keys.sorted().prefix(100) {
                let safeName = name.count <= 80 && name.range(of: "^[A-Za-z][A-Za-z0-9_.\\[\\]-]*$", options: .regularExpression) != nil ? name : "[private field]"
                safe[safeName] = sanitized(object[name]!, key: name, depth: depth + 1)
            }
            return safe
        }
        if let array = value as? [Any] { return array.prefix(50).map { sanitized($0, key: key, depth: depth + 1) } }
        if let number = value as? NSNumber {
            if CFGetTypeID(number) == CFBooleanGetTypeID() || publicNumbers.contains(field) { return number }
            return "[redacted]"
        }
        if let text = value as? String {
            if ["h5url", "smilefurrymemory", "url", "websocketurl", "openurl", "quietsimplexquiet"].contains(field), let url = URL(string: text) { return safeURL(url) }
            if field == "data", let data = text.data(using: .utf8), data.count <= 2 * 1024 * 1024,
               let object = try? JSONSerialization.jsonObject(with: data) { return sanitized(object, depth: depth + 1) }
            if ["appid", "whiskercollarowner", "cornertreattreat", "calmdemoquiet", "ripplesimplexsample"].contains(field), text == YalovyRegistrationContext.appID { return text }
            if ["appversion", "warmthroutinemoment", "snugglefetchsharing", "nexusplainfable", "ambercindersandbox"].contains(field),
               text.range(of: "^[0-9]{1,4}(\\.[0-9]{1,4}){0,3}$", options: .regularExpression) != nil { return text }
            if ["accept", "content-type"].contains(field) {
                let mime = text.split(separator: ";", maxSplits: 1).first.map(String.init)?.lowercased() ?? ""
                if ["application/json", "multipart/form-data", "application/octet-stream", "text/html", "text/plain", "image/jpeg", "image/png"].contains(mime) { return mime }
            }
            if ["region", "feedfriendshipmemory", "canvasstartermosaic"].contains(field),
               text.range(of: "^[a-z]{2}(-[a-z]+){1,2}-[0-9]$", options: .regularExpression) != nil { return text }
            if ["status", "naptimetailmood", "accessmode", "playtimewhiskerdiscover", "reason", "fetchmeetupmemory",
                "event", "action", "source", "state", "encoding", "freshbreezeclean", "brightfablemini", "gentlemosaicsmall"].contains(field), publicStates.contains(text) { return text }
            return "[redacted text]"
        }
        return "[body omitted]"
    }

    static func safeURL(_ url: URL) -> String {
        guard var parts = URLComponents(url: url, resolvingAgainstBaseURL: false) else { return "[invalid URL]" }
        parts.user = nil
        parts.password = nil
        if parts.path.hasPrefix("/keys/") { parts.path = "/keys/[redacted]/requestToken" }
        else if !YalovyRegistrationRoute.allCases.contains(where: { $0.path == parts.path || $0.networkPath == parts.path }),
                !["", "/", "/index.html", "/app/p", "/yalovy/houette/check"].contains(parts.path) {
            parts.path = "/[redacted-path]"
        }
        if parts.query != nil { parts.query = "redacted" }
        if parts.fragment != nil { parts.fragment = "redacted" }
        return parts.string ?? "[invalid URL]"
    }

    private static func bodyRecord(_ data: Data, contentType: String?) -> Any {
        if contentType?.lowercased().hasPrefix("multipart/") == true { return "[multipart body omitted; \(data.count) bytes]" }
        guard data.count <= 2 * 1024 * 1024, let object = try? JSONSerialization.jsonObject(with: data) else {
            return "[body omitted; \(data.count) bytes]"
        }
        return sanitized(object)
    }

    private static func emit(_ record: [String: Any]) {
        guard let data = try? JSONSerialization.data(withJSONObject: record, options: [.sortedKeys]),
              let text = String(data: data, encoding: .utf8) else { return }
        print("[Yalovy API] \(text)")
    }
}

/// Device routing/face verification is deliberately separate from account authentication.
struct YalovyRegistrationContext {
    static var appID: String { AnniversaryMemoir.Registration.appID }
    static var serviceVersion: String { AnniversaryMemoir.Registration.version }
    let deviceID: String
    let pushToken: String?

    var bridgeValue: [String: Any] {
        var value: [String: Any] = ["registrationEnvironment": AnniversaryMemoir.Registration.environment,
            "appId": Self.appID, "appVersion": Self.serviceVersion,
            "deviceId": deviceID, "baseUrl": YalovyRegistrationService.baseURL.absoluteString,
            "paths": Dictionary(uniqueKeysWithValues: YalovyRegistrationRoute.allCases.map { ($0.rawValue, $0.path) })]
        if let pushToken, !pushToken.isEmpty { value["pushToken"] = pushToken }
        return value
    }
}

enum YalovyRegistrationRoute: String, CaseIterable {
    case open, userStatus, session, result, decline
    var path: String {
        switch self {
        case .open: return "/client/face-verification/open"
        case .userStatus: return "/client/face-verification/user-status"
        case .session: return "/client/face-verification/session"
        case .result: return "/client/face-verification/result"
        case .decline: return "/client/face-verification/decline"
        }
    }
    // H5 保持原始路由语义；只有实际 HTTP 请求选择当前环境的路径。
    var networkPath: String { AnniversaryMemoir.Registration.paths[rawValue] ?? path }
}

struct YalovyRegistrationReply {
    let status: Int
    /// The original v2 envelope is passed to H5 without field conversion.
    let body: [String: Any]
    var bridgeValue: [String: Any] { ["status": status, "body": body] }
    var succeeded: Bool {
        guard (200..<300).contains(status), let code = body["code"] as? NSNumber,
              CFGetTypeID(code) != CFBooleanGetTypeID() else { return false }
        return code.doubleValue == 0
    }
}

struct YalovyRegistrationDestination {
    let url: URL
    let credential: [String: Any]?

    init?(reply: YalovyRegistrationReply) {
        guard reply.succeeded, let text = reply.body["h5Url"] as? String,
              let url = Self.validURL(text) else { return nil }
        self.url = url
        self.credential = reply.body["longtoken"] as? [String: Any]
    }

    static func validURL(_ text: String) -> URL? {
        guard text == text.trimmingCharacters(in: .whitespacesAndNewlines),
              text.count <= 16_384, !text.unicodeScalars.contains(where: { CharacterSet.controlCharacters.contains($0) }), let url = URL(string: text),
              url.scheme?.lowercased() == "https", url.host?.isEmpty == false,
              url.user == nil, url.password == nil else { return nil }
        return url
    }
}

enum YalovyRegistrationError: LocalizedError {
    case invalidRequest, invalidResponse, unavailable, missingBundle
    var errorDescription: String? {
        switch self {
        case .invalidRequest: return "The request is incomplete. Please check your details and try again."
        case .invalidResponse: return "The verification service returned an invalid response. Please try again."
        case .unavailable: return "Unable to connect. Please try again."
        case .missingBundle: return "The registration page is unavailable. Please reinstall the app."
        }
    }
}

/// Normal 保留原 v2 字节；test 只在 HTTP 边界转换已确认的顶层字段。
final class YalovyRegistrationService {
    static var baseURL: URL { AnniversaryMemoir.Registration.baseURL }
    private static let maximumBodySize = 128 * 1024
    let context: YalovyRegistrationContext
    private let network: URLSession

    init(context: YalovyRegistrationContext, network: URLSession = .shared) {
        self.context = context
        self.network = network
    }

    func request(_ route: YalovyRegistrationRoute, body: Data,
                 contentType: String = "application/json", headers: [String: String]? = nil) throws -> URLRequest {
        guard !context.deviceID.isEmpty, context.deviceID.count <= 128,
              !context.deviceID.unicodeScalars.contains(where: { CharacterSet.controlCharacters.contains($0) }),
              !body.isEmpty, body.count <= Self.maximumBodySize, contentType == "application/json",
              (try? JSONSerialization.jsonObject(with: body)) is [String: Any] else {
            throw YalovyRegistrationError.invalidRequest
        }
        let identity = ["content-type": contentType, "appid": YalovyRegistrationContext.appID,
                        "appversion": YalovyRegistrationContext.serviceVersion, "deviceno": context.deviceID]
        if let headers {
            var supplied: [String: String] = [:]
            for (key, value) in headers {
                guard supplied.updateValue(value, forKey: key.lowercased()) == nil else {
                    throw YalovyRegistrationError.invalidRequest
                }
            }
            guard supplied == identity else { throw YalovyRegistrationError.invalidRequest }
        }
        var request = URLRequest(url: Self.baseURL.appendingPathComponent(route.networkPath),
                                 cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 20)
        request.httpMethod = "POST"
        let names = AnniversaryMemoir.Registration.headers
        request.setValue(YalovyRegistrationContext.appID, forHTTPHeaderField: names["appId"] ?? "appId")
        request.setValue(YalovyRegistrationContext.serviceVersion, forHTTPHeaderField: names["appVersion"] ?? "appVersion")
        request.setValue(context.deviceID, forHTTPHeaderField: names["deviceNo"] ?? "deviceNo")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue(contentType, forHTTPHeaderField: "Content-Type")
        request.httpBody = try networkBody(body, route: route)
        return request
    }

    private func networkBody(_ body: Data, route: YalovyRegistrationRoute) throws -> Data {
        let fields = AnniversaryMemoir.Registration.requestFields
        guard !fields.isEmpty else { return body } // 正式环境原字节不动，包括未知字段。
        guard var object = try JSONSerialization.jsonObject(with: body) as? [String: Any] else {
            throw YalovyRegistrationError.invalidRequest
        }
        if AnniversaryMemoir.Registration.omitLoginPassword, [.open, .userStatus].contains(route) {
            object.removeValue(forKey: "password") // 测试契约仅允许 Result 保存密码哈希。
        }
        var wire: [String: Any] = [:]
        for (key, value) in object {
            guard !fields.values.contains(key) else { throw YalovyRegistrationError.invalidRequest }
            wire[fields[key] ?? key] = value // 不递归改写未知对象、AWS 参数或第三方凭据。
        }
        return try JSONSerialization.data(withJSONObject: wire)
    }

    private func pageBody(_ wire: [String: Any]) throws -> [String: Any] {
        let fields = AnniversaryMemoir.Registration.responseFields
        guard !fields.isEmpty else { return wire }
        let names = Dictionary(uniqueKeysWithValues: fields.map { ($0.value, $0.key) })
        var body: [String: Any] = [:]
        for (key, value) in wire {
            let name = names[key] ?? key
            guard body[name] == nil else { throw YalovyRegistrationError.invalidResponse }
            body[name] = value // longtoken 仅还原外层键，整个内部对象原样透传。
        }
        return body
    }

    func send(_ route: YalovyRegistrationRoute, body: Data,
              contentType: String = "application/json", headers: [String: String]? = nil) async throws -> YalovyRegistrationReply {
        let request = try request(route, body: body, contentType: contentType, headers: headers)
        let trace = YalovyAPITrace.begin(request, service: "registration.\(route.rawValue)")
        do {
            let (data, response) = try await network.data(for: request, delegate: YalovyRegistrationRedirectPolicy())
            YalovyAPITrace.receive(data, response: response, id: trace)
            try Task.checkCancellation()
            guard let response = response as? HTTPURLResponse, data.count <= 2 * 1024 * 1024 else { throw YalovyRegistrationError.invalidResponse }
            let wire: [String: Any]
            if let object = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] {
                wire = try pageBody(object)
            } else if !(200..<300).contains(response.statusCode) {
                wire = ["code": response.statusCode,
                        "message": "The service is temporarily unavailable. Please try again."]
            } else { throw YalovyRegistrationError.invalidResponse }
            let reply = YalovyRegistrationReply(status: response.statusCode, body: wire)
            // H5 始终使用原 v2 语义；只有本次成功返回的 URL 可授权跳转。
            if [.open, .result].contains(route), reply.succeeded, let value = wire["h5Url"] {
                guard let text = value as? String, YalovyRegistrationDestination.validURL(text) != nil else {
                    throw YalovyRegistrationError.invalidResponse
                }
            }
            return reply
        } catch {
            YalovyAPITrace.fail(error, id: trace)
            throw error
        }
    }

    /// Existing business-socket refresh has no visible H5 and needs only device routing.
    func sendOpen() async throws -> YalovyRegistrationReply {
        var body: [String: Any] = [:]
        if let token = context.pushToken, !token.isEmpty {
            guard token.count <= 512 else { throw YalovyRegistrationError.invalidRequest }
            body["pushToken"] = token
        }
        let encoded = try JSONSerialization.data(withJSONObject: body)
        _ = try request(.open, body: encoded) // Reject invalid local configuration before retrying network failures.
        while true {
            try Task.checkCancellation()
            do {
                let reply = try await send(.open, body: encoded)
                if reply.succeeded, let newUser = reply.body["isNewUser"] as? NSNumber,
                   CFGetTypeID(newUser) == CFBooleanGetTypeID(),
                   let message = reply.body["message"] as? String,
                   !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                   YalovyRegistrationDestination(reply: reply) != nil {
                    return reply
                }
            } catch { try Task.checkCancellation() }
            try await Task.sleep(nanoseconds: 1_500_000_000)
        }
    }
}

private final class YalovyRegistrationRedirectPolicy: NSObject, URLSessionTaskDelegate {
    func urlSession(_ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse,
                    newRequest request: URLRequest, completionHandler: @escaping (URLRequest?) -> Void) {
        guard let url = request.url, url.scheme?.lowercased() == "https", url.host?.lowercased() == YalovyRegistrationService.baseURL.host,
              (url.port ?? 443) == 443, YalovyRegistrationRoute.allCases.contains(where: { $0.networkPath == url.path }) else {
            return completionHandler(nil)
        }
        completionHandler(request)
    }
}
