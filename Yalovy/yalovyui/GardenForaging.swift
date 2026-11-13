import Foundation

// Wire fields and persisted keys retain their existing values.
enum GardenForaging {
    static let apiURL = AnniversaryMemoir.Environment.apiBaseURL
    static let bootstrapPath = AnniversaryMemoir.API.bootstrapPath
    static let confirmationPath = AnniversaryMemoir.API.confirmationPath
    static let pushKey = AnniversaryMemoir.Storage.pushTokenKey
    static let close = AnniversaryMemoir.Bridge.closeAction

    static func text(_ value: Any?) -> String? {
        guard let value = value as? String else { return nil }
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    static func dictionary(_ value: Any?) -> [String: Any]? {
        if let value = value as? [String: Any] { return value }
        guard let value = value as? String, let data = value.data(using: .utf8) else { return nil }
        return (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
    }

    static func sameOrigin(_ lhs: URL, _ rhs: URL) -> Bool {
        func port(_ url: URL) -> Int { url.port ?? (url.scheme == "https" ? 443 : 80) }
        return lhs.scheme?.lowercased() == rhs.scheme?.lowercased()
            && lhs.host?.lowercased() == rhs.host?.lowercased() && port(lhs) == port(rhs)
    }

    static func action(_ payload: [String: Any]) -> String? {
        typealias B = AnniversaryMemoir.Bridge
        let fields = [(B.purchaseSelector, B.purchaseAction), (B.closeSelector, close),
                      (B.openSelector, B.openAction), (B.forwardSelector, B.forwardAction)]
        let matches = fields.filter { text(payload[$0.0]) == $0.1 }
        return matches.count == 1 ? matches.first?.1 : nil
    }

    static func externalURL(_ value: Any?) -> URL? {
        guard var value = text(value) else { return nil }
        if value.hasPrefix("["), value.hasSuffix(")"), let range = value.range(of: "](", options: .backwards) {
            value = String(value[range.upperBound...].dropLast())
        }
        return text(value).flatMap(URL.init(string:))
    }

    static func purchaseResult(order: String, product: String, status: String, message: String,
                               reason: String? = nil) -> [String: Any] {
        typealias C = AnniversaryMemoir.Callback
        var payload: [String: Any] = [C.event: C.purchaseEvent, C.orderID: order, C.productID: product,
                                    C.success: status == "verified", C.status: status, C.message: message]
        if let reason { payload[C.reason] = reason }
        return payload
    }
}

struct YalovyBConnection {
    let pageURL: URL
    let channel: String
    let socketURL: URL
}

enum YalovyBError: LocalizedError {
    case summerImaginationCanvas, summerReflectionCanvas
    var errorDescription: String? {
        switch self {
        case .summerImaginationCanvas: return "Unable to connect. Please try again."
        case .summerReflectionCanvas: return "Your purchase is awaiting confirmation. Please try again later."
        }
    }
}
