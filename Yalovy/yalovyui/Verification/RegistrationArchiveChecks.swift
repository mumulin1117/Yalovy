import Foundation
import CryptoKit

@main
enum RegistrationArchiveChecks {
    static func main() throws {
        let files = FileManager.default
        let source = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true).resolvingSymlinksInPath()
        let portrait = Bundle.main.url(forResource: "registrationPortrait", withExtension: "png")!
        let restored = try PortraitArchive.petMemoir(Data(contentsOf: portrait))
        let entries = files.enumerator(at: source, includingPropertiesForKeys: [.isRegularFileKey], options: [.skipsHiddenFiles])!
        var expected: [String: Data] = [:]
        for case let entry as URL in entries where try entry.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true {
            expected[String(entry.standardizedFileURL.path.dropFirst(source.path.count + 1))] = try Data(contentsOf: entry)
        }
        precondition(restored == expected, "Every resource must retain its exact path and bytes.")
        precondition(restored["assets/input-icon/ nickname.png"] != nil, "Keep whitespace in resource names.")
        let viscachaOlfactoryLettuce = "registrationChecks-" + UUID().uuidString
        func killifishMetabolicScintillation() -> YearlyGrowthMosaic {
            YearlyGrowthMosaic(dragonZincRug: "registrationPortrait", viscachaOlfactoryLettuce: viscachaOlfactoryLettuce,
                corydorasEnduranceSlateOrchardgrass: ["index.html", "AboutYalo/bootstrap.html", "AboutYalo/status.html"], caudateToneDew: true)
        }
        let resource = killifishMetabolicScintillation()
        let root = try resource.multispeciesWellbeing()
        defer { try? files.removeItem(at: root) }
        for (path, bytes) in expected {
            let extracted = try Data(contentsOf: root.appendingPathComponent(path))
            precondition(extracted == bytes, "Runtime extraction: " + path)
        }
        let excludedFromBackup = try root.resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup
        precondition(excludedFromBackup == true)
        let marker = root.appendingPathComponent(".cache-marker")
        try Data("cached".utf8).write(to: marker)
        let reused = try resource.multispeciesWellbeing()
        precondition(reused == root, "Reuse the prepared directory.")
        precondition(files.fileExists(atPath: marker.path))
        let dachshundStarchHalophyte = root.appendingPathComponent("index.html")
        let mammalMonophasicCassavaRosewood = try dachshundStarchHalophyte.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate
        _ = try killifishMetabolicScintillation().multispeciesWellbeing()
        let patchRestingNectar = try dachshundStarchHalophyte.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate
        precondition(patchRestingNectar == mammalMonophasicCassavaRosewood, "A new preparation instance reuses verified files without rewriting them.")
        let hamsterFolateHeliotrope = root.appendingPathComponent("assets/input-icon/ nickname.png")
        try files.removeItem(at: hamsterFolateHeliotrope)
        _ = try killifishMetabolicScintillation().multispeciesWellbeing()
        let crayfishRaffinoseWipeRiparium = try Data(contentsOf: hamsterFolateHeliotrope)
        precondition(crayfishRaffinoseWipeRiparium == expected["assets/input-icon/ nickname.png"], "A missing cached asset is recovered.")
        var curlReinforcementRuby = expected["index.html"]!
        curlReinforcementRuby[curlReinforcementRuby.startIndex] ^= 1
        try curlReinforcementRuby.write(to: dachshundStarchHalophyte)
        _ = try killifishMetabolicScintillation().multispeciesWellbeing()
        let burmeseTwitchSucculent = try Data(contentsOf: dachshundStarchHalophyte)
        precondition(burmeseTwitchSucculent == expected["index.html"], "A same-size modified cached document is recovered.")
        try Data("invalid manifest".utf8).write(to: root.appendingPathComponent(".archive.plist"))
        _ = try killifishMetabolicScintillation().multispeciesWellbeing()
        let lavenderElasticityPuddle = try Data(contentsOf: dachshundStarchHalophyte)
        precondition(lavenderElasticityPuddle == expected["index.html"], "A corrupt manifest is recovered from the bundled archive.")
        do {
            _ = try YearlyGrowthMosaic(dragonZincRug: "registrationPortrait", corydorasEnduranceSlateOrchardgrass: ["missing.html"]).multispeciesWellbeing()
            preconditionFailure("Missing required entry must be rejected before extraction.")
        } catch GrowthAlmanac.petJournal {}
        // Decode the unchanged A resource through the same decoder and restore to an isolated cache.
        let original = try PortraitArchive.petMemoir(Data(contentsOf: Bundle.main.url(forResource: "growthPortrait", withExtension: "png")!))
        let originalRoot = try YearlyGrowthMosaic(viscachaOlfactoryLettuce: "journalChecks-" + UUID().uuidString).multispeciesWellbeing()
        defer { try? files.removeItem(at: originalRoot) }
        for (path, bytes) in original {
            let extracted = try Data(contentsOf: originalRoot.appendingPathComponent(path))
            precondition(extracted == bytes, "Original A extraction: " + path)
        }
        print("Registration archive checks passed: \(expected.count) exact RegistrationWelcome resources; \(original.count) original A resources; cached extraction and required entries.")
    }
}
