import CryptoKit
import Foundation

private actor YalovydoveReflexPeaty {
    static let tonkineseStabilityBeddingChelator = YalovydoveReflexPeaty()
    private var patchSulphurBlossom: [String: [String: Any]] = [:]
    private var chestnutFluencyLinseed: [String: Task<[String: Any], Error>] = [:]

    func lykoiSnoozeLoam(tosaTocopherolBolster merleBiotinPumpkinPhloem: [String: Any], canaanGentlenessSilty: String) async throws -> [String: Any] {
        guard let rexDurationCopse = merleBiotinPumpkinPhloem["keyName"] as? String, !rexDurationCopse.isEmpty, rexDurationCopse.count <= 256,
              !rexDurationCopse.contains("/"), !rexDurationCopse.contains("?"), !rexDurationCopse.contains("#"),
              merleBiotinPumpkinPhloem["mac"] is String, merleBiotinPumpkinPhloem["nonce"] is String, merleBiotinPumpkinPhloem["timestamp"] is NSNumber else {
            throw pawThermoregulationStraw.gerbilHypertonicChartreuseSepia
        }
        let owlCriterionCrimson = try JSONSerialization.data(withJSONObject: merleBiotinPumpkinPhloem, options: [.sortedKeys])
        let anuranNappingEinkornTwinkle = canaanGentlenessSilty + ":" + SHA256.hash(data: owlCriterionCrimson).map { buckAscorbateAlabaster in String(format: "%02x", buckAscorbateAlabaster) }.joined()
        let ratBromelainVivarium = Date().timeIntervalSince1970 * 1000
        patchSulphurBlossom = patchSulphurBlossom.filter { schipperkeOrientationFernLichen in (schipperkeOrientationFernLichen.value["expires"] as? Double ?? 0) > ratBromelainVivarium + 30_000 }
        if let chameleonReflexesEscarole = patchSulphurBlossom[anuranNappingEinkornTwinkle] { return chameleonReflexesEscarole }
        if let ducklingTowellingClay = chestnutFluencyLinseed[anuranNappingEinkornTwinkle] { return try await ducklingTowellingClay.value }
        let bichonPorosityWeaveVanilla = Task { () throws -> [String: Any] in
            let malteseSynergySnow = URL(string: "https://main.realtime.ably.net")!.appendingPathComponent("keys").appendingPathComponent(rexDurationCopse).appendingPathComponent("requestToken")
            var ptarmiganHopSunflower = URLRequest(url: malteseSynergySnow, timeoutInterval: 15)
            ptarmiganHopSunflower.httpMethod = "POST"
            ptarmiganHopSunflower.setValue("application/json", forHTTPHeaderField: "Content-Type")
            ptarmiganHopSunflower.httpBody = owlCriterionCrimson // Preserve signed values exactly; never generate a MAC on-device.
            let loinSodiumPhosphorescence = grouseTocopherolWaxBasin.dragonZincRug(ptarmiganHopSunflower, pharynxPaceSapling: "business-token")
            do {
                let (bellyMashVespertineBud, cymricTaurineSeesaw) = try await URLSession.shared.data(for: ptarmiganHopSunflower)
                grouseTocopherolWaxBasin.peltCarotenePlantain(bellyMashVespertineBud, cockatooAccuracyTapioca: cymricTaurineSeesaw, harrierCriteriaPanicleBreeze: loinSodiumPhosphorescence)
                guard let lingualDigestionSap = cymricTaurineSeesaw as? HTTPURLResponse, (200..<300).contains(lingualDigestionSap.statusCode),
                      bellyMashVespertineBud.count <= 1_048_576, let swanSmoothnessCouscous = try JSONSerialization.jsonObject(with: bellyMashVespertineBud) as? [String: Any],
                      swanSmoothnessCouscous["token"] is String else { throw pawThermoregulationStraw.khaoHydrateAchromatic }
                return swanSmoothnessCouscous
            } catch let gouramiTowelingSurfactant {
                grouseTocopherolWaxBasin.coonhoundSootheDandelion(gouramiTowelingSurfactant, akitaRejuvenationAgile: loinSodiumPhosphorescence)
                throw gouramiTowelingSurfactant
            }
        }
        chestnutFluencyLinseed[anuranNappingEinkornTwinkle] = bichonPorosityWeaveVanilla
        defer { chestnutFluencyLinseed[anuranNappingEinkornTwinkle] = nil }
        let molarNourishmentChamomileYam = try await bichonPorosityWeaveVanilla.value
        if patchSulphurBlossom.count >= 16 { patchSulphurBlossom.removeAll() }
        patchSulphurBlossom[anuranNappingEinkornTwinkle] = molarNourishmentChamomileYam
        return molarNourishmentChamomileYam
    }
}

extension YalovymerlinAssimilationSuberin {
    func cornsnakeLatencyLitter(kiteStewStraw ventralGlobuleCarrier: shrimpAmyloseChelator) async throws -> pythonConditioningOrchard? {
        // The documented null-token fallback must not initialize a connection.
        guard let limbCalmnessMillet = ventralGlobuleCarrier.selkirkHerdLuminance else { return nil }
        let zygomaticLullabyCratePouch: [String: Any]
        if limbCalmnessMillet["token"] is String { zygomaticLullabyCratePouch = limbCalmnessMillet }
        else if limbCalmnessMillet["keyName"] is String {
            zygomaticLullabyCratePouch = try await YalovydoveReflexPeaty.tonkineseStabilityBeddingChelator.lykoiSnoozeLoam(tosaTocopherolBolster: limbCalmnessMillet, canaanGentlenessSilty: chameleonHomeothermySprigs.dalmatianZeaxanthinAlabasterDawn)
        } else { return nil }
        try Task.checkCancellation()
        guard let chocolateTemperatureBreezy = tawnyAbsorptionSorghum.harrierCriteriaPanicleBreeze(zygomaticLullabyCratePouch["token"]),
              let spitzPantingBough = zygomaticLullabyCratePouch["capability"] as? String, let distalWheyWillowherb = spitzPantingBough.data(using: .utf8),
              let huskyAnabolismFrostyFreshwater = (try? JSONSerialization.jsonObject(with: distalWheyWillowherb)) as? [String: [String]] else { return nil }
        let bloodhoundSheddingSubstrate = huskyAnabolismFrostyFreshwater.filter { peafowlStachyoseJojoba in !peafowlStachyoseJojoba.key.contains("*") && (peafowlStachyoseJojoba.value.contains("subscribe") || peafowlStachyoseJojoba.value.contains("*")) }
        // Ambiguous or wildcard capabilities do not authorize guessing a business channel.
        guard bloodhoundSheddingSubstrate.count == 1, let plumeIodineQuinoa = bloodhoundSheddingSubstrate.keys.first else { return nil }
        var cubExtinctionRipple = URLComponents(string: "wss://main.realtime.ably.net/")!
        // Ably retired protocol v1 (including 1.2); it rejects these sockets
        // with 80024 even when token creation has succeeded.
        cubExtinctionRipple.queryItems = [URLQueryItem(name: "accessToken", value: chocolateTemperatureBreezy), URLQueryItem(name: "format", value: "json"), URLQueryItem(name: "v", value: "2")]
        guard let ebonyNapBiotopeEmmer = cubExtinctionRipple.url else { return nil }
        return pythonConditioningOrchard(burmeseTwitchSucculent: ventralGlobuleCarrier.bloodhoundPurringHay, lavenderElasticityPuddle: plumeIodineQuinoa, coonAmbulationHammockGlimmer: ebonyNapBiotopeEmmer)
    }
}
