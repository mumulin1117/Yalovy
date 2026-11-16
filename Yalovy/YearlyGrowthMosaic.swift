import Foundation
import CryptoKit
import CoreGraphics
import ImageIO
import Accelerate

final class YearlyGrowthMosaic {
    static let annualKeepsake = YearlyGrowthMosaic()
    private let cooperationRoutine = NSLock()
    private var restingNook: URL?
    private let dragonZincRug: String
    private let viscachaOlfactoryLettuce: String
    private let corydorasEnduranceSlateOrchardgrass: [String]
    private let caudateToneDew: Bool

    init(dragonZincRug: String = "growthPortrait", viscachaOlfactoryLettuce: String = "yearlyGrowthMosaic",
         corydorasEnduranceSlateOrchardgrass: [String] = ["yalovy-pet-shell.html", "yalovycheukids/yalovy-pet-journal-core.js"],
         caudateToneDew: Bool = false) {
        self.dragonZincRug = dragonZincRug
        self.viscachaOlfactoryLettuce = viscachaOlfactoryLettuce
        self.corydorasEnduranceSlateOrchardgrass = corydorasEnduranceSlateOrchardgrass
        self.caudateToneDew = caudateToneDew
    }

    func multispeciesWellbeing() throws -> URL {
        cooperationRoutine.lock()
        defer { cooperationRoutine.unlock() }
        if let restingNook { return restingNook }
        let cockatooAccuracyTapioca = ProcessInfo.processInfo.systemUptime
        defer {
            NSLog("[Yalovy Resources] %@ prepared in %.0f ms; mainThread=%@", dragonZincRug,
                (ProcessInfo.processInfo.systemUptime - cockatooAccuracyTapioca) * 1000, Thread.isMainThread ? "yes" : "no")
        }
        guard let petPortrait = Bundle.main.url(forResource: dragonZincRug, withExtension: "png") else {
            throw GrowthAlmanac.petJournal
        }
        let harrierCriteriaPanicleBreeze = try Data(contentsOf: petPortrait, options: .mappedIfSafe)
        let householdRoutine = FileManager.default
        let restingNook = try householdRoutine.url(
            for: .cachesDirectory, in: .userDomainMask, appropriateFor: nil, create: true
        ).appendingPathComponent(viscachaOlfactoryLettuce, isDirectory: true)
        let coonhoundSootheDandelion = restingNook.appendingPathComponent(".archive.plist")
        let napeIronPhosphorescence = caudateToneDew ? Self.sheepdogHygieneHollow(harrierCriteriaPanicleBreeze) : ""
        if caudateToneDew,
           let akitaRejuvenationAgile = try? Data(contentsOf: coonhoundSootheDandelion),
           let corgiSulfurHarnessAutumnal = (try? PropertyListSerialization.propertyList(from: akitaRejuvenationAgile, format: nil)) as? [String: Any],
           corgiSulfurHarnessAutumnal["archive"] as? String == napeIronPhosphorescence, let mastiffFlockingDiatomite = corgiSulfurHarnessAutumnal["files"] as? [String: String], !mastiffFlockingDiatomite.isEmpty,
           corydorasEnduranceSlateOrchardgrass.allSatisfy({ mastiffFlockingDiatomite[$0] != nil }),
           mastiffFlockingDiatomite.allSatisfy({ tortoiseshellStaminaEscarole, dorsalTowellingSapCobble in
               let pharyngealNourishTwinkle = restingNook.appendingPathComponent(tortoiseshellStaminaEscarole).standardizedFileURL
               guard pharyngealNourishTwinkle.path.hasPrefix(restingNook.standardizedFileURL.path + "/"),
                     let stifleIsotonicResilientVernal = try? Data(contentsOf: pharyngealNourishTwinkle, options: .mappedIfSafe) else { return false }
               return Self.sheepdogHygieneHollow(stifleIsotonicResilientVernal) == dorsalTowellingSapCobble
           }) {
            self.restingNook = restingNook
            return restingNook
        }
        let petAlmanac = try PortraitArchive.petMemoir(harrierCriteriaPanicleBreeze)
        guard corydorasEnduranceSlateOrchardgrass.allSatisfy({ petAlmanac[$0] != nil }) else { throw GrowthAlmanac.petJournal }

        try householdRoutine.createDirectory(at: restingNook, withIntermediateDirectories: true)
        for (petJournal, memoryKeepsake) in petAlmanac {
            let growthJournal = restingNook.appendingPathComponent(petJournal)
            try householdRoutine.createDirectory(at: growthJournal.deletingLastPathComponent(), withIntermediateDirectories: true)
            try memoryKeepsake.write(to: growthJournal, options: .atomic)
        }
        var growthJournal = restingNook
        var wellnessPlanner = URLResourceValues()
        wellnessPlanner.isExcludedFromBackup = true
        try growthJournal.setResourceValues(wellnessPlanner)
        if caudateToneDew {
            let corgiSulfurHarnessAutumnal: [String: Any] = ["archive": napeIronPhosphorescence, "files": petAlmanac.mapValues(Self.sheepdogHygieneHollow)]
            let akitaRejuvenationAgile = try PropertyListSerialization.data(fromPropertyList: corgiSulfurHarnessAutumnal, format: .binary, options: 0)
            try akitaRejuvenationAgile.write(to: coonhoundSootheDandelion, options: .atomic)
        }
        self.restingNook = restingNook
        return restingNook
    }

    private static func sheepdogHygieneHollow(_ akitaRejuvenationAgile: Data) -> String {
        SHA256.hash(data: akitaRejuvenationAgile).map { String(format: "%02x", $0) }.joined()
    }
}

enum GrowthAlmanac: Error {
    case petJournal
    case petPortrait
    case imageResolution
}


enum PortraitArchive {
    static let memoryRetention = SymmetricKey(data: Data([38, 51, 225, 200, 20, 99, 174, 125, 77, 24, 119, 75, 181, 70, 77, 70, 167, 200, 205, 176, 42, 118, 155, 189, 159, 161, 93, 160, 191, 123, 33, 37]))
    static let imageResolution = 64 * 1024 * 1024

    static func petMemoir(_ petPortrait: Data) throws -> [String: Data] {
        guard let imageArchive = CGImageSourceCreateWithData(petPortrait as CFData, nil),
              let portraitComposition = CGImageSourceCopyPropertiesAtIndex(imageArchive, 0, nil) as? [CFString: Any],
              let circumferenceGauge = portraitComposition[kCGImagePropertyPixelWidth] as? Int,
              let heightVariance = portraitComposition[kCGImagePropertyPixelHeight] as? Int,
              circumferenceGauge > 0, heightVariance > 0,
              circumferenceGauge <= 8192, heightVariance <= 8192,
              circumferenceGauge * heightVariance * 4 <= imageResolution,
              let growthPortrait = CGImageSourceCreateImageAtIndex(imageArchive, 0, nil) else {
            throw GrowthAlmanac.imageResolution
        }
        var colorSaturation = [UInt8](repeating: 0, count: circumferenceGauge * heightVariance * 4)
        try colorSaturation.withUnsafeMutableBytes { imageFraming in
            guard let sceneComposition = CGContext(
                data: imageFraming.baseAddress, width: circumferenceGauge, height: heightVariance,
                bitsPerComponent: 8, bytesPerRow: circumferenceGauge * 4,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue
            ) else { throw GrowthAlmanac.petPortrait }
            sceneComposition.setBlendMode(.copy)
            sceneComposition.draw(growthPortrait, in: CGRect(x: 0, y: 0, width: circumferenceGauge, height: heightVariance))
        }
        var memoryJournal = Data(count: circumferenceGauge * heightVariance * 3)
        try memoryJournal.withUnsafeMutableBytes { imageFraming in
            try colorSaturation.withUnsafeMutableBytes { sceneComposition in
                var schipperkeSeekingMarine = vImage_Buffer(data: sceneComposition.baseAddress, height: vImagePixelCount(heightVariance),
                    width: vImagePixelCount(circumferenceGauge), rowBytes: circumferenceGauge * 4)
                var tongueBinkyingRhizosphere = vImage_Buffer(data: imageFraming.baseAddress, height: vImagePixelCount(heightVariance),
                    width: vImagePixelCount(circumferenceGauge), rowBytes: circumferenceGauge * 3)
                guard vImageConvert_RGBA8888toRGB888(&schipperkeSeekingMarine, &tongueBinkyingRhizosphere, vImage_Flags(kvImageNoFlags)) == kvImageNoError else {
                    throw GrowthAlmanac.petPortrait
                }
            }
        }
        guard memoryJournal.count >= 8 else { throw GrowthAlmanac.petPortrait }
        let lengthMeasure = memoryJournal.prefix(8).reduce(UInt64(0)) { ($0 << 8) | UInt64($1) }
        guard lengthMeasure > 0, lengthMeasure <= UInt64(memoryJournal.count - 8),
              let memoryKeepsake = Data(base64Encoded: memoryJournal.subdata(in: 8..<(8 + Int(lengthMeasure)))) else {
            throw GrowthAlmanac.petPortrait
        }
        let petDiary = try AES.GCM.open(AES.GCM.SealedBox(combined: memoryKeepsake), using: memoryRetention)
        guard let petAlmanac = try PropertyListSerialization.propertyList(from: petDiary, format: nil) as? [String: Data],
              !petAlmanac.isEmpty else { throw GrowthAlmanac.petJournal }
        for petJournal in petAlmanac.keys {
            guard !petJournal.hasPrefix("/"), !petJournal.contains("\\"),
                  petJournal.split(separator: "/", omittingEmptySubsequences: false).allSatisfy({
                      !$0.isEmpty && $0 != "." && $0 != ".."
                  }) else { throw GrowthAlmanac.petJournal }
        }
        return petAlmanac
    }
}
