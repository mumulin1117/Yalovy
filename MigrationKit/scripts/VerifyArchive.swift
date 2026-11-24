import Foundation
import Darwin

@main
struct VerifyArchive {
    static func main() {
        do { try run() }
        catch {
            FileHandle.standardError.write(Data((error.localizedDescription + "\n").utf8))
            exit(1)
        }
    }

    static func run() throws {
        guard CommandLine.arguments.count == 3 else { throw Failure.arguments }
        let root = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true).standardizedFileURL
        let archive = try Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[2]))
        let decoded = try PortraitArchive.petMemoir(archive)
        guard let enumerator = FileManager.default.enumerator(at: root, includingPropertiesForKeys: [.isRegularFileKey]) else { throw Failure.files }
        var expected: [String: Data] = [:]
        while let url = enumerator.nextObject() as? URL {
            guard try url.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true else { continue }
            let child = url.standardizedFileURL.path
            guard child.hasPrefix(root.path + "/") else { throw Failure.files }
            let name = String(child.dropFirst(root.path.count + 1))
            if url.lastPathComponent == ".DS_Store" || name == "migration-h5-report.json" { continue }
            expected[name] = try Data(contentsOf: url)
        }
        guard !expected.isEmpty, expected == decoded else {
            let missing = Set(expected.keys).subtracting(decoded.keys).sorted()
            let unexpected = Set(decoded.keys).subtracting(expected.keys).sorted()
            let changed = Set(expected.keys).intersection(decoded.keys).filter { expected[$0] != decoded[$0] }.sorted()
            throw NSError(domain: "MigrationArchive", code: 1, userInfo: [NSLocalizedDescriptionKey: "Archive mismatch; missing=\(missing), unexpected=\(unexpected), changed=\(changed)"])
        }
    }

    enum Failure: Error { case arguments, files, bytes }
}
