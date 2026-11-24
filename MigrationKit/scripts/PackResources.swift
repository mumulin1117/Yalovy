import Foundation
import CryptoKit
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
import Darwin

@main
struct PackResources {
    static func main() {
        do { try run() }
        catch {
            FileHandle.standardError.write(Data((error.localizedDescription + "\n").utf8))
            exit(1)
        }
    }

    static func run() throws {
        guard CommandLine.arguments.count == 4 else { throw Failure.arguments }
        let root = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true).standardizedFileURL
        let destination = URL(fileURLWithPath: CommandLine.arguments[2])
        let profile = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[3]))) as? [String: Any]
        guard let resources = profile?["resources"] as? [String: Any],
              let keyText = resources["archiveKeyHex"] as? String, keyText.count == 64 else { throw Failure.key }
        let chars = Array(keyText)
        let keyBytes = stride(from: 0, to: chars.count, by: 2).compactMap { UInt8(String(chars[$0...($0 + 1)]), radix: 16) }
        guard keyBytes.count == 32 else { throw Failure.key }
        guard let enumerator = FileManager.default.enumerator(at: root, includingPropertiesForKeys: [.isRegularFileKey, .isSymbolicLinkKey]) else { throw Failure.files }
        var files: [String: Data] = [:]
        while let url = enumerator.nextObject() as? URL {
            let attributes = try url.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey])
            guard attributes.isSymbolicLink != true else { throw Failure.files }
            guard attributes.isRegularFile == true else { continue }
            let child = url.standardizedFileURL.path
            guard child.hasPrefix(root.path + "/") else { throw Failure.files }
            let name = String(child.dropFirst(root.path.count + 1))
            if url.lastPathComponent == ".DS_Store" || name == "migration-h5-report.json" { continue }
            guard !name.isEmpty, !name.hasPrefix("/"), !name.contains("\\"),
                  name.split(separator: "/").allSatisfy({ $0 != "." && $0 != ".." }) else { throw Failure.files }
            files[name] = try Data(contentsOf: url)
        }
        guard files["index.html"] != nil, files["AboutYalo/bootstrap.html"] != nil,
              files["AboutYalo/status.html"] != nil else { throw Failure.files }
        let plaintext = try PropertyListSerialization.data(fromPropertyList: files, format: .binary, options: 0)
        let key = SymmetricKey(data: Data(keyBytes))
        guard let combined = try AES.GCM.seal(plaintext, using: key).combined else { throw Failure.key }
        let payload = Data(combined.base64EncodedString().utf8)
        let size = UInt64(payload.count)
        var rgb = Data((0..<8).reversed().map { UInt8((size >> ($0 * 8)) & 255) })
        rgb.append(payload)
        let width = 1024
        let height = (rgb.count + width * 3 - 1) / (width * 3)
        guard height > 0, height <= 8192, width * height * 4 <= 64 * 1024 * 1024 else { throw Failure.size }
        rgb.append(Data(count: width * height * 3 - rgb.count))
        var rgba = Data(count: width * height * 4)
        rgba.withUnsafeMutableBytes { out in
            rgb.withUnsafeBytes { input in
                let source = input.bindMemory(to: UInt8.self)
                let target = out.bindMemory(to: UInt8.self)
                for pixel in 0..<(width * height) {
                    target[pixel * 4] = source[pixel * 3]
                    target[pixel * 4 + 1] = source[pixel * 3 + 1]
                    target[pixel * 4 + 2] = source[pixel * 3 + 2]
                    target[pixel * 4 + 3] = 255
                }
            }
        }
        guard let provider = CGDataProvider(data: rgba as CFData),
              let image = CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32,
                                  bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                  bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue),
                                  provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent),
              let output = CGImageDestinationCreateWithURL(destination as CFURL, UTType.png.identifier as CFString, 1, nil) else { throw Failure.image }
        CGImageDestinationAddImage(output, image, nil)
        guard CGImageDestinationFinalize(output) else { throw Failure.image }
        guard try AES.GCM.open(AES.GCM.SealedBox(combined: combined), using: key) == plaintext else { throw Failure.key }
    }

    enum Failure: Error { case arguments, key, files, size, image }
}
