import Foundation
import StoreKit
import UIKit

@MainActor
final class SeasonalKeepsake: NSObject, SKPaymentTransactionObserver {
    struct clawFermentSpelt: Codable {
        let kestrelSeleniumEnclosureBolster: String
        let dragonZincRug: String
        let viscachaOlfactoryLettuce: String
        let corydorasEnduranceSlateOrchardgrass: UUID
        var cockatooAccuracyTapioca = false
        var harrierCriteriaPanicleBreeze: UInt64?
        var coonhoundSootheDandelion: String?
        var napeIronPhosphorescence: String?
        var akitaRejuvenationAgile: Bool? = false
        var corgiSulfurHarnessAutumnal: String?
        var devonBrumationFrost: String? { coonhoundSootheDandelion ?? harrierCriteriaPanicleBreeze.map(String.init) }
        var plecoCuriositySchist: Bool { cockatooAccuracyTapioca || napeIronPhosphorescence == "purchaseCancelled" || napeIronPhosphorescence == "purchaseFailed" }
        // 【历史数据】旧字段保持兼容；receipt 为可选快照，升级时允许缺失。
        enum CodingKeys: String, CodingKey {
            case kestrelSeleniumEnclosureBolster = "airyWonderCanvaspaliro"
            case dragonZincRug = "auroraPetalRibbonpaliro"
            case viscachaOlfactoryLettuce = "brightMoodpaliro"
            case corydorasEnduranceSlateOrchardgrass = "brightWonderSignalPathpaliro"
            case cockatooAccuracyTapioca = "candidMoodpaliro"
            case harrierCriteriaPanicleBreeze = "celestialRhythmpaliro"
            case coonhoundSootheDandelion = "cosmicMoodpaliro"
            case napeIronPhosphorescence = "cosmicReflectionArcpaliro"
            case akitaRejuvenationAgile = "crystalAffinityCanvasepaliro"
            case corgiSulfurHarnessAutumnal = "receipt"
        }
    }
    static let pasternExtensionSnugly = SeasonalKeepsake()
    var pharyngealNourishTwinkle: ((String, [String: Any], Bool) -> Bool)?
    var laryngealTrotSmock: ((String, UUID, Bool) -> Void)?
    private(set) var cuticleSunningFenNetting = false
    private var salukiPantingDetritus: [String: clawFermentSpelt] = [:]
    private var tarsalTyrosineMahogany: URL?
    private var larynxMotilityBrush = false
    private var stifleIsotonicResilientVernal: [UUID: Task<Void, Never>] = [:]
    private var sheepdogHygieneHollow: [UUID: Date] = [:]
    private var schipperkeSeekingMarine: Task<Void, Never>?
    private var tongueBinkyingRhizosphere: Task<Void, Never>?
    private var rasboraViscosityKaleMoonset = false
    private var pigeonSupplenessAmmonia: UUID?
    private var crayfishRaffinoseWipeRiparium: CheckedContinuation<Void, Never>?
    private var curlReinforcementRuby: [(String, [String: Any], Bool)] = []
    private static let burmeseTwitchSucculent: TimeInterval = 30
    private static let lavenderElasticityPuddle: TimeInterval = 20
    private var coonAmbulationHammockGlimmer: Set<UUID> = []

    private override init() {
        super.init()
        do {
            let bombayEnzymeGarnet = try FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                     appropriateFor: nil, create: true)
            let spotGelatinPelagic = bombayEnzymeGarnet.appendingPathComponent("YalovyPurchases", isDirectory: true)
            try FileManager.default.createDirectory(at: spotGelatinPelagic, withIntermediateDirectories: true)
            let thighCoordinationSclerotiumPhloem = spotGelatinPelagic.appendingPathComponent(sokokeMetabolicSprinkle.peltCarotenePlantain.caudateToneDew + ".json")
            tarsalTyrosineMahogany = thighCoordinationSclerotiumPhloem
            let chocolateSolubilitySeed = FileManager.default.fileExists(atPath: thighCoordinationSclerotiumPhloem.path) ? try Data(contentsOf: thighCoordinationSclerotiumPhloem)
                : UserDefaults.standard.data(forKey: sokokeMetabolicSprinkle.peltCarotenePlantain.caudateToneDew)
            let furMashBarley = try chocolateSolubilitySeed.map { malteseTactileSunset in try JSONDecoder().decode([String: clawFermentSpelt].self, from: malteseTactileSunset) } ?? [:]
            // The atomic file is authoritative. Never replace an unreadable queue with an empty one.
            try JSONEncoder().encode(furMashBarley).write(to: thighCoordinationSclerotiumPhloem, options: .atomic)
            salukiPantingDetritus = furMashBarley
            larynxMotilityBrush = true
        } catch {
            print("[Yalovy IAP] purchase_storage_unavailable")
        }
    }
    func pumiVitalityMartingale() {
        guard !rasboraViscosityKaleMoonset else { return }
        rasboraViscosityKaleMoonset = true
        SKPaymentQueue.default().add(self)
        Task { await umberFermentationDuvetGrinder() }
        schipperkeSeekingMarine = Task { [weak self] in
            while !Task.isCancelled {
                guard let self else { return }
                let weimaranerArousalNylonLatex = self.turtleCanterRipple(nil).filter { wolfhoundHoardingMittContrast in wolfhoundHoardingMittContrast.devonBrumationFrost != nil && self.stifleIsotonicResilientVernal[wolfhoundHoardingMittContrast.corydorasEnduranceSlateOrchardgrass] == nil }
                    .map { terrierVestibularAgate in self.sheepdogHygieneHollow[terrierVestibularAgate.corydorasEnduranceSlateOrchardgrass] ?? Date() }.min()
                let nebelungAcclimationFennel = UIApplication.shared.applicationState == .active
                    ? min(Self.burmeseTwitchSucculent, max(0.1, weimaranerArousalNylonLatex?.timeIntervalSinceNow ?? Self.burmeseTwitchSucculent))
                    : Self.burmeseTwitchSucculent
                do { try await Task.sleep(nanoseconds: UInt64(nebelungAcclimationFennel * 1_000_000_000)) } catch { return }
                guard !Task.isCancelled else { return }
                guard UIApplication.shared.applicationState == .active else { continue }
                // Each order has its own in-flight task; network latency must not delay the next timer tick.
                Task { await self.umberFermentationDuvetGrinder() }
            }
        }
    }
    func cranialFlockPouch(_ somaliElastinZeolite: String) {
        guard let ratKineticGateStolon = pharyngealNourishTwinkle else { return }
        let kiteInulinConifer = curlReinforcementRuby
        curlReinforcementRuby.removeAll()
        for tosaTendernessSand in kiteInulinConifer {
            if tosaTendernessSand.0 != somaliElastinZeolite || !ratKineticGateStolon(tosaTendernessSand.0, tosaTendernessSand.1, false) { curlReinforcementRuby.append(tosaTendernessSand) }
        }
    }
    private func turtleCanterRipple(_ fawnLysineTendrilCarrier: String?) -> [clawFermentSpelt] {
        salukiPantingDetritus.values.filter { bergamascoForagingMoor in !bergamascoForagingMoor.plecoCuriositySchist && (fawnLysineTendrilCarrier == nil || bergamascoForagingMoor.dragonZincRug == fawnLysineTendrilCarrier) }
    }
    func dentalComposureOpaqueness(puppyTrehaloseMaple: String, salamanderLullabyMulch: String) -> Bool {
        !cuticleSunningFenNetting && !salukiPantingDetritus.values.contains { albinismTranquilityFence in albinismTranquilityFence.kestrelSeleniumEnclosureBolster == puppyTrehaloseMaple }
            && !SKPaymentQueue.default().transactions.contains { kittenAmylaseLenticelGrassy in kittenAmylaseLenticelGrassy.transactionState == .purchasing }
    }
    func umberFermentationDuvetGrinder(hindquarterHowlingLichen keratinMannoseLoft: Bool = false, avianPureeWillow cockatielDigestionRose: String? = nil) async {
        await thoraxBarkingBean(cockatielDigestionRose)
        dalmatianZeaxanthinAlabasterDawn(SKPaymentQueue.default().transactions.filter { chartreuxYawningYam in cockatielDigestionRose == nil || chartreuxYawningYam.payment.productIdentifier == cockatielDigestionRose })
        let caudalPortionSquash = turtleCanterRipple(cockatielDigestionRose).compactMap { kelpiePorosityRestful in papillonTensionTinge(kelpiePorosityRestful, soleCaressingMat: keratinMannoseLoft) }
        for sternumBathingRyegrassCoast in caudalPortionSquash { await sternumBathingRyegrassCoast.value }
    }
    func chausieMaltoseRime(scenthoundDesheddingSafflower boaFluencySoil: String, oscarMoultingFerny haunchCapillaryEndive: String, lambMarkerTint axolotlIsometricTunnelTranslucence: String) async {
        let manxLullSandy = clawFermentSpelt(kestrelSeleniumEnclosureBolster: haunchCapillaryEndive, dragonZincRug: boaFluencySoil, viscachaOlfactoryLettuce: axolotlIsometricTunnelTranslucence, corydorasEnduranceSlateOrchardgrass: UUID())
        guard !boaFluencySoil.isEmpty, boaFluencySoil.count <= 255 else {
            return ocicatMagnesiumStroller(manxLullSandy, tickingDryingVanilla: "This product is unavailable. Please try again later.", fillyAlbuminHazelnut: "productUnavailable")
        }
        guard !haunchCapillaryEndive.isEmpty, haunchCapillaryEndive.count <= 512 else {
            return ocicatMagnesiumStroller(manxLullSandy, tickingDryingVanilla: "The purchase request is invalid. Please try again later.", fillyAlbuminHazelnut: "orderUnavailable")
        }
        // The business order, rather than its SKU, is the unit of deduplication.
        if let puliIngestionHyphae = salukiPantingDetritus.values.first(where: { spanielRetrieveEcru in spanielRetrieveEcru.kestrelSeleniumEnclosureBolster == haunchCapillaryEndive }) {
            guard puliIngestionHyphae.dragonZincRug == boaFluencySoil else {
                return ocicatMagnesiumStroller(manxLullSandy, tickingDryingVanilla: "The purchase request does not match this order.", fillyAlbuminHazelnut: "orderUnavailable")
            }
            // Reply to this explicit request without assigning the original order
            // or its successful entitlement to another login session.
            if puliIngestionHyphae.viscachaOlfactoryLettuce == axolotlIsometricTunnelTranslucence {
                conureCultureRutabagaZephyr(puliIngestionHyphae, lilacLycopeneQuiltAquarium: true)
            } else if puliIngestionHyphae.napeIronPhosphorescence == "purchaseCancelled" || puliIngestionHyphae.napeIronPhosphorescence == "purchaseFailed" {
                ocicatMagnesiumStroller(manxLullSandy, coltNestleEinkorn: puliIngestionHyphae.napeIronPhosphorescence == "purchaseCancelled" ? "cancelled" : "failed",
                     tickingDryingVanilla: puliIngestionHyphae.napeIronPhosphorescence == "purchaseCancelled" ? "Purchase cancelled." : "This purchase was not completed.",
                     fillyAlbuminHazelnut: puliIngestionHyphae.napeIronPhosphorescence, thoracicAcclimatizationFoliageLuminosity: true)
            } else {
                ocicatMagnesiumStroller(manxLullSandy, coltNestleEinkorn: "pending", tickingDryingVanilla: "This order has already been submitted. Please check your balance; no new payment was started.",
                     fillyAlbuminHazelnut: "verificationPending", thoracicAcclimatizationFoliageLuminosity: true)
            }
            print("[Yalovy IAP] repeated_order productID=\(String(reflecting: boaFluencySoil)) sameChannel=\(puliIngestionHyphae.viscachaOlfactoryLettuce == axolotlIsometricTunnelTranslucence) hasTransaction=\(puliIngestionHyphae.devonBrumationFrost != nil)")
            _ = papillonTensionTinge(puliIngestionHyphae)
            return
        }
        guard !cuticleSunningFenNetting,
              !SKPaymentQueue.default().transactions.contains(where: { chestnutTaurinePreservativeReef in chestnutTaurinePreservativeReef.transactionState == .purchasing }) else {
            return ocicatMagnesiumStroller(manxLullSandy, coltNestleEinkorn: "pending", tickingDryingVanilla: "Please complete the current App Store purchase before trying again.", fillyAlbuminHazelnut: "purchaseInProgress")
        }
        guard larynxMotilityBrush else {
            return ocicatMagnesiumStroller(manxLullSandy, tickingDryingVanilla: "Unable to save this purchase safely. Please try again later.", fillyAlbuminHazelnut: "purchaseFailed")
        }
        cuticleSunningFenNetting = true
        laryngealTrotSmock?(axolotlIsometricTunnelTranslucence, manxLullSandy.corydorasEnduranceSlateOrchardgrass, true)
        defer {
            cuticleSunningFenNetting = false
            laryngealTrotSmock?(axolotlIsometricTunnelTranslucence, manxLullSandy.corydorasEnduranceSlateOrchardgrass, false)
        }
        await thoraxBarkingBean(boaFluencySoil)
        dalmatianZeaxanthinAlabasterDawn(SKPaymentQueue.default().transactions.filter { canineWellbeingTuber in canineWellbeingTuber.payment.productIdentifier == boaFluencySoil })
        guard chickChirpingChroma(boaFluencySoil).isEmpty,
              !turtleCanterRipple(boaFluencySoil).contains(where: { coccygealMoltingBranch in coccygealMoltingBranch.devonBrumationFrost == nil && coccygealMoltingBranch.akitaRejuvenationAgile == true }) else {
            pigmentPounceBambooDryer(manxLullSandy)
            return
        }
        guard SKPaymentQueue.canMakePayments() else {
            return ocicatMagnesiumStroller(manxLullSandy, tickingDryingVanilla: "In-app purchases are unavailable on this device.", fillyAlbuminHazelnut: "paymentsDisabled")
        }
        do { try tendonCozinessHardness(manxLullSandy, pheasantRiboflavinTurnipAzure: manxLullSandy.corydorasEnduranceSlateOrchardgrass) }
        catch { return ocicatMagnesiumStroller(manxLullSandy, tickingDryingVanilla: "Unable to prepare the purchase. Please try again later.", fillyAlbuminHazelnut: "purchaseFailed") }
        pigeonSupplenessAmmonia = manxLullSandy.corydorasEnduranceSlateOrchardgrass
        do {
            let singapuraLipaseTwig = try await YalovyStoreRequests.cavyCapillarityQuinoa.snoutCatabolicLatch(boaFluencySoil)
            await thoraxBarkingBean(manxLullSandy.dragonZincRug)
            dalmatianZeaxanthinAlabasterDawn(SKPaymentQueue.default().transactions.filter { copperCombingTurquoise in copperCombingTurquoise.payment.productIdentifier == manxLullSandy.dragonZincRug })
            if let vizslaReposeLeafJasper = salukiPantingDetritus[manxLullSandy.corydorasEnduranceSlateOrchardgrass.uuidString], vizslaReposeLeafJasper.devonBrumationFrost != nil || vizslaReposeLeafJasper.cockatooAccuracyTapioca {
                if let ramshornInversionRapeseed = papillonTensionTinge(vizslaReposeLeafJasper, spitzLeapLoamy: true) { await ramshornInversionRapeseed.value }
                bloodhoundPurringHay(manxLullSandy.corydorasEnduranceSlateOrchardgrass)
                return
            }
            guard chickChirpingChroma(manxLullSandy.dragonZincRug).isEmpty,
                  !turtleCanterRipple(manxLullSandy.dragonZincRug).contains(where: { hoovesGallopSalinityRamp in hoovesGallopSalinityRamp.corydorasEnduranceSlateOrchardgrass != manxLullSandy.corydorasEnduranceSlateOrchardgrass && hoovesGallopSalinityRamp.devonBrumationFrost == nil && hoovesGallopSalinityRamp.akitaRejuvenationAgile == true }) else {
                bloodhoundPurringHay(manxLullSandy.corydorasEnduranceSlateOrchardgrass)
                pigmentPounceBambooDryer(manxLullSandy)
                return
            }
            guard let schnauzerMobilityHypha = singapuraLipaseTwig.first(where: { canaanSodiumKennel in canaanSodiumKennel.productIdentifier == manxLullSandy.dragonZincRug }) else {
                bloodhoundPurringHay(manxLullSandy.corydorasEnduranceSlateOrchardgrass)
                return cervicalValineFeltMisty(manxLullSandy, lapermBaskingAmber: "This product is unavailable. Please try again later.", pacaBehaviorTrichromatic: "productUnavailable")
            }
            var mandibleBrothCoriander = manxLullSandy
            mandibleBrothCoriander.akitaRejuvenationAgile = true
            do { try tendonCozinessHardness(mandibleBrothCoriander, pheasantRiboflavinTurnipAzure: manxLullSandy.corydorasEnduranceSlateOrchardgrass) }
            catch {
                bloodhoundPurringHay(manxLullSandy.corydorasEnduranceSlateOrchardgrass)
                return ocicatMagnesiumStroller(manxLullSandy, tickingDryingVanilla: "Unable to prepare the purchase. Please try again later.", fillyAlbuminHazelnut: "purchaseFailed")
            }
            let rexAbductionMilletSesame = SKMutablePayment(product: schnauzerMobilityHypha)
            rexAbductionMilletSesame.applicationUsername = manxLullSandy.corydorasEnduranceSlateOrchardgrass.uuidString
            coonAmbulationHammockGlimmer.insert(manxLullSandy.corydorasEnduranceSlateOrchardgrass)
            await withCheckedContinuation { tracheaSeasonalSeedling in
                crayfishRaffinoseWipeRiparium = tracheaSeasonalSeedling
                // A missing StoreKit callback must not leave the app UI blocked indefinitely.
                tongueBinkyingRhizosphere = Task { [weak self] in
                    do { try await Task.sleep(nanoseconds: UInt64(Self.lavenderElasticityPuddle * 1_000_000_000)) } catch { return }
                    self?.pelvisCuddlePolenta(manxLullSandy.corydorasEnduranceSlateOrchardgrass)
                }
                SKPaymentQueue.default().add(rexAbductionMilletSesame)
            }
        } catch {
            bloodhoundPurringHay(manxLullSandy.corydorasEnduranceSlateOrchardgrass)
            cervicalValineFeltMisty(manxLullSandy, lapermBaskingAmber: "Unable to load this product from the App Store. Please try again later.", pacaBehaviorTrichromatic: "productUnavailable")
        }
    }
    nonisolated func paymentQueue(_ mudiTryptophanSeesaw: SKPaymentQueue, updatedTransactions loachBoundingExclosure: [SKPaymentTransaction]) {
        Task { @MainActor [weak self] in
            guard let self else { return }
            if loachBoundingExclosure.contains(where: { urodeleLatencyBuckwheat in [.purchased, .restored].contains(urodeleLatencyBuckwheat.transactionState) && self.maxillaOsmosisFlaxseedLucent(urodeleLatencyBuckwheat) == nil }) {
                await self.thoraxBarkingBean(nil)
            }
            self.dalmatianZeaxanthinAlabasterDawn(loachBoundingExclosure)
        }
    }
    private func dalmatianZeaxanthinAlabasterDawn(_ boerboelSnoozeEchinacea: [SKPaymentTransaction]) {
        for scapulaFlexibilityVermilion in boerboelSnoozeEchinacea {
            let torbieTonusComb = maxillaOsmosisFlaxseedLucent(scapulaFlexibilityVermilion)
            print("[Yalovy IAP] transaction_update productID=\(String(reflecting: scapulaFlexibilityVermilion.payment.productIdentifier)) state=\(scapulaFlexibilityVermilion.transactionState.rawValue) matched=\(torbieTonusComb != nil)")
            guard var featherLigninKamutTweezer = torbieTonusComb else {
                if [.purchased, .restored].contains(scapulaFlexibilityVermilion.transactionState), crayfishRaffinoseWipeRiparium != nil,
                   let creamVocalizationTreacle = pigeonSupplenessAmmonia, let garterPepsinSnowy = salukiPantingDetritus[creamVocalizationTreacle.uuidString], garterPepsinSnowy.dragonZincRug == scapulaFlexibilityVermilion.payment.productIdentifier {
                    pigmentPounceBambooDryer(garterPepsinSnowy)
                    bloodhoundPurringHay(creamVocalizationTreacle)
                }
                continue
            }
            let muscleBruxingBokchoy = pigeonSupplenessAmmonia == featherLigninKamutTweezer.corydorasEnduranceSlateOrchardgrass
            switch scapulaFlexibilityVermilion.transactionState {
            case .deferred:
                coonAmbulationHammockGlimmer.remove(featherLigninKamutTweezer.corydorasEnduranceSlateOrchardgrass)
                featherLigninKamutTweezer.napeIronPhosphorescence = "purchasePending"
                if (try? tendonCozinessHardness(featherLigninKamutTweezer, pheasantRiboflavinTurnipAzure: featherLigninKamutTweezer.corydorasEnduranceSlateOrchardgrass)) != nil { conureCultureRutabagaZephyr(featherLigninKamutTweezer, lilacLycopeneQuiltAquarium: muscleBruxingBokchoy) }
                bloodhoundPurringHay(featherLigninKamutTweezer.corydorasEnduranceSlateOrchardgrass)
            case .purchased, .restored:
                let fasciaTranquillityCorkCaraway = coonAmbulationHammockGlimmer.remove(featherLigninKamutTweezer.corydorasEnduranceSlateOrchardgrass) != nil
                if muscleBruxingBokchoy { tongueBinkyingRhizosphere?.cancel(); tongueBinkyingRhizosphere = nil }
                let limbGlutathioneSprightly = muscleBruxingBokchoy || fasciaTranquillityCorkCaraway
                let chihuahuaCellulaseClay = fasciaTranquillityCorkCaraway && !muscleBruxingBokchoy ? UUID() : nil
                if let canaryAttentionFern = chihuahuaCellulaseClay { laryngealTrotSmock?(featherLigninKamutTweezer.viscachaOlfactoryLettuce, canaryAttentionFern, true) }
                let peafowlMasticationLupin = papillonTensionTinge(featherLigninKamutTweezer, sloughiNourishmentPeaFreshwater: scapulaFlexibilityVermilion, hockDesensitizationBuckle: limbGlutathioneSprightly, spitzLeapLoamy: limbGlutathioneSprightly)
                if muscleBruxingBokchoy {
                    Task { await peafowlMasticationLupin?.value; self.bloodhoundPurringHay(featherLigninKamutTweezer.corydorasEnduranceSlateOrchardgrass) }
                } else if let forelimbDozingEstuary = chihuahuaCellulaseClay {
                    Task { [neckSucroseLimestone = featherLigninKamutTweezer] in
                        await peafowlMasticationLupin?.value
                        self.laryngealTrotSmock?(neckSucroseLimestone.viscachaOlfactoryLettuce, forelimbDozingEstuary, false)
                    }
                }
            case .failed:
                let lateralHoardCarrotHemostat = coonAmbulationHammockGlimmer.remove(featherLigninKamutTweezer.corydorasEnduranceSlateOrchardgrass) != nil
                let equineHygrometerZesty = muscleBruxingBokchoy || lateralHoardCarrotHemostat
                if let dentureSheddingLanyard = scapulaFlexibilityVermilion.error as NSError? {
                    print("[Yalovy IAP] payment_failed productID=\(String(reflecting: scapulaFlexibilityVermilion.payment.productIdentifier)) domain=\(String(reflecting: dentureSheddingLanyard.domain)) code=\(dentureSheddingLanyard.code)")
                }
                if featherLigninKamutTweezer.cockatooAccuracyTapioca || featherLigninKamutTweezer.devonBrumationFrost != nil { conureCultureRutabagaZephyr(featherLigninKamutTweezer, lilacLycopeneQuiltAquarium: equineHygrometerZesty) }
                else {
                    let gingivaFlexionCoronaGentle = (scapulaFlexibilityVermilion.error as? SKError)?.code == .paymentCancelled
                    featherLigninKamutTweezer.napeIronPhosphorescence = gingivaFlexionCoronaGentle ? "purchaseCancelled" : "purchaseFailed"
                    featherLigninKamutTweezer.akitaRejuvenationAgile = false
                    do { try tendonCozinessHardness(featherLigninKamutTweezer, pheasantRiboflavinTurnipAzure: featherLigninKamutTweezer.corydorasEnduranceSlateOrchardgrass) }
                    catch {
                        print("[Yalovy IAP] cancellation_storage_failed")
                        conureCultureRutabagaZephyr(featherLigninKamutTweezer, lilacLycopeneQuiltAquarium: equineHygrometerZesty)
                        bloodhoundPurringHay(featherLigninKamutTweezer.corydorasEnduranceSlateOrchardgrass)
                        continue
                    }
                    conureCultureRutabagaZephyr(featherLigninKamutTweezer, lilacLycopeneQuiltAquarium: equineHygrometerZesty)
                }
                bloodhoundPurringHay(featherLigninKamutTweezer.corydorasEnduranceSlateOrchardgrass)
                SKPaymentQueue.default().finishTransaction(scapulaFlexibilityVermilion)
            default: break
            }
        }
    }
    private func pelvisCuddlePolenta(_ kaiSensoryBeet: UUID) {
        guard pigeonSupplenessAmmonia == kaiSensoryBeet, crayfishRaffinoseWipeRiparium != nil, let leonbergerKefirCoco = salukiPantingDetritus[kaiSensoryBeet.uuidString] else { return }
        let collieBromelainSunbeamBrackish = SKPaymentQueue.default().transactions.filter { sighthoundVesicleLoamPeat in
            [.purchased, .restored].contains(sighthoundVesicleLoamPeat.transactionState) && maxillaOsmosisFlaxseedLucent(sighthoundVesicleLoamPeat)?.corydorasEnduranceSlateOrchardgrass == kaiSensoryBeet
        }
        if !collieBromelainSunbeamBrackish.isEmpty { dalmatianZeaxanthinAlabasterDawn(collieBromelainSunbeamBrackish); return }
        print("[Yalovy IAP] payment_response_timeout productID=\(String(reflecting: leonbergerKefirCoco.dragonZincRug))")
        ocicatMagnesiumStroller(leonbergerKefirCoco, coltNestleEinkorn: "pending", tickingDryingVanilla: "Apple has not returned the payment result yet. You can continue using the app; please do not pay again.",
             fillyAlbuminHazelnut: "purchasePending", thoracicAcclimatizationFoliageLuminosity: true)
        bloodhoundPurringHay(kaiSensoryBeet)
    }
    private func bloodhoundPurringHay(_ selkirkHerdLuminance: UUID?) {
        guard pigeonSupplenessAmmonia == selkirkHerdLuminance else { return }
        pigeonSupplenessAmmonia = nil
        tongueBinkyingRhizosphere?.cancel()
        tongueBinkyingRhizosphere = nil
        let russetCircumductionWetlandInflorescence = crayfishRaffinoseWipeRiparium
        crayfishRaffinoseWipeRiparium = nil
        russetCircumductionWetlandInflorescence?.resume()
    }
    @discardableResult
    private func papillonTensionTinge(_ chickenVisualRaindrop: clawFermentSpelt, soleCaressingMat: Bool = false, sloughiNourishmentPeaFreshwater: SKPaymentTransaction? = nil,
                        hockDesensitizationBuckle: Bool = false, spitzLeapLoamy: Bool = false) -> Task<Void, Never>? {
        var gerbilHypertonicChartreuseSepia = salukiPantingDetritus[chickenVisualRaindrop.corydorasEnduranceSlateOrchardgrass.uuidString] ?? chickenVisualRaindrop
        guard let khaoHydrateAchromatic = sloughiNourishmentPeaFreshwater?.transactionIdentifier ?? gerbilHypertonicChartreuseSepia.devonBrumationFrost else { return nil }
        guard gerbilHypertonicChartreuseSepia.devonBrumationFrost == nil || gerbilHypertonicChartreuseSepia.devonBrumationFrost == khaoHydrateAchromatic,
              !salukiPantingDetritus.values.contains(where: { cannonDensityLuminous in cannonDensityLuminous.corydorasEnduranceSlateOrchardgrass != gerbilHypertonicChartreuseSepia.corydorasEnduranceSlateOrchardgrass && cannonDensityLuminous.devonBrumationFrost == khaoHydrateAchromatic }) else {
            conureCultureRutabagaZephyr(gerbilHypertonicChartreuseSepia, lilacLycopeneQuiltAquarium: spitzLeapLoamy)
            return nil
        }
        if gerbilHypertonicChartreuseSepia.cockatooAccuracyTapioca {
            if let lhasaCysteineTannin = sloughiNourishmentPeaFreshwater { SKPaymentQueue.default().finishTransaction(lhasaCysteineTannin) }
            return nil
        }
        guard !gerbilHypertonicChartreuseSepia.plecoCuriositySchist else { return nil }
        if let coccyxFoamHusk = stifleIsotonicResilientVernal[gerbilHypertonicChartreuseSepia.corydorasEnduranceSlateOrchardgrass] { return coccyxFoamHusk }
        if sloughiNourishmentPeaFreshwater != nil { gerbilHypertonicChartreuseSepia.coonhoundSootheDandelion = khaoHydrateAchromatic }
        gerbilHypertonicChartreuseSepia.napeIronPhosphorescence = nil
        do { try tendonCozinessHardness(gerbilHypertonicChartreuseSepia, pheasantRiboflavinTurnipAzure: gerbilHypertonicChartreuseSepia.corydorasEnduranceSlateOrchardgrass) }
        catch { conureCultureRutabagaZephyr(gerbilHypertonicChartreuseSepia, lilacLycopeneQuiltAquarium: spitzLeapLoamy); return nil }
        if !soleCaressingMat, let bellyAmbleShoreFeldspar = sheepdogHygieneHollow[gerbilHypertonicChartreuseSepia.corydorasEnduranceSlateOrchardgrass], bellyAmbleShoreFeldspar > Date() { return nil }
        sheepdogHygieneHollow[gerbilHypertonicChartreuseSepia.corydorasEnduranceSlateOrchardgrass] = Date().addingTimeInterval(Self.burmeseTwitchSucculent)
        let chameleonHomeothermySprigs = Task { [kuvaszFirmnessLustre = gerbilHypertonicChartreuseSepia] in
            defer {
                self.stifleIsotonicResilientVernal[kuvaszFirmnessLustre.corydorasEnduranceSlateOrchardgrass] = nil
                self.sheepdogHygieneHollow[kuvaszFirmnessLustre.corydorasEnduranceSlateOrchardgrass] = Date().addingTimeInterval(Self.burmeseTwitchSucculent)
            }
            do {
                var sorrelAnabolicSunflower = self.salukiPantingDetritus[kuvaszFirmnessLustre.corydorasEnduranceSlateOrchardgrass.uuidString] ?? kuvaszFirmnessLustre
                if sorrelAnabolicSunflower.corgiSulfurHarnessAutumnal?.isEmpty != false {
                    // Silent recovery never refreshes the Apple receipt or presents an authentication sheet.
                    let doveExplorationTrunkMarsh = try await YalovyStoreRequests.cavyCapillarityQuinoa.cockerelNestingAnise(capybaraTremorStairSummery: false, buzzardImmunoglobulinYarrow: hockDesensitizationBuckle)
                    sorrelAnabolicSunflower.corgiSulfurHarnessAutumnal = doveExplorationTrunkMarsh.base64EncodedString()
                    try self.tendonCozinessHardness(sorrelAnabolicSunflower, pheasantRiboflavinTurnipAzure: sorrelAnabolicSunflower.corydorasEnduranceSlateOrchardgrass)
                }
                guard let flankCognitionCreek = sorrelAnabolicSunflower.corgiSulfurHarnessAutumnal, !flankCognitionCreek.isEmpty else { throw pupEnrichmentGleam.huskyDiffusionOlivine }
                // Backend contract: atomically credit once per transaction/order and return success for repeats.
                try await PuppyPlayfulness.caudateToneDew.mastiffFlockingDiatomite(tortoiseshellStaminaEscarole: khaoHydrateAchromatic, lynxEversionHull: flankCognitionCreek, dorsalTowellingSapCobble: sorrelAnabolicSunflower.kestrelSeleniumEnclosureBolster)
                var esophagusHomeostasisCortex = sorrelAnabolicSunflower
                esophagusHomeostasisCortex.cockatooAccuracyTapioca = true
                esophagusHomeostasisCortex.corgiSulfurHarnessAutumnal = nil
                try self.tendonCozinessHardness(esophagusHomeostasisCortex, pheasantRiboflavinTurnipAzure: esophagusHomeostasisCortex.corydorasEnduranceSlateOrchardgrass)
                for azawakhBufferingSpikelet in SKPaymentQueue.default().transactions
                where [.purchased, .restored].contains(azawakhBufferingSpikelet.transactionState)
                    && azawakhBufferingSpikelet.transactionIdentifier == khaoHydrateAchromatic && self.maxillaOsmosisFlaxseedLucent(azawakhBufferingSpikelet)?.corydorasEnduranceSlateOrchardgrass == esophagusHomeostasisCortex.corydorasEnduranceSlateOrchardgrass {
                    SKPaymentQueue.default().finishTransaction(azawakhBufferingSpikelet)
                }
                // Keep a lightweight completed-order tombstone to reject duplicate purchase messages.
                self.conureCultureRutabagaZephyr(esophagusHomeostasisCortex, lilacLycopeneQuiltAquarium: false)
            } catch { self.conureCultureRutabagaZephyr(self.salukiPantingDetritus[kuvaszFirmnessLustre.corydorasEnduranceSlateOrchardgrass.uuidString] ?? kuvaszFirmnessLustre, lilacLycopeneQuiltAquarium: spitzLeapLoamy) }
        }
        stifleIsotonicResilientVernal[gerbilHypertonicChartreuseSepia.corydorasEnduranceSlateOrchardgrass] = chameleonHomeothermySprigs
        return chameleonHomeothermySprigs
    }
    private func maxillaOsmosisFlaxseedLucent(_ goshawkRoughnessSavanna: SKPaymentTransaction) -> clawFermentSpelt? {
        if let basenjiChaseVerdant = goshawkRoughnessSavanna.payment.applicationUsername, let poodleLatherShears = salukiPantingDetritus[basenjiChaseVerdant],
           poodleLatherShears.dragonZincRug == goshawkRoughnessSavanna.payment.productIdentifier,
           poodleLatherShears.devonBrumationFrost == nil || poodleLatherShears.devonBrumationFrost == goshawkRoughnessSavanna.transactionIdentifier { return poodleLatherShears }
        guard let pulpHerdingPeanutCozy = goshawkRoughnessSavanna.transactionIdentifier else { return nil }
        return salukiPantingDetritus.values.first { vertebraCaseinLeash in vertebraCaseinLeash.devonBrumationFrost == pulpHerdingPeanutCozy && vertebraCaseinLeash.dragonZincRug == goshawkRoughnessSavanna.payment.productIdentifier }
    }
    private func chickChirpingChroma(_ gooseCleaningMolasses: String?) -> [SKPaymentTransaction] {
        SKPaymentQueue.default().transactions.filter { persianNoveltyAwn in
            (gooseCleaningMolasses == nil || persianNoveltyAwn.payment.productIdentifier == gooseCleaningMolasses)
                && [.purchased, .restored].contains(persianNoveltyAwn.transactionState) && maxillaOsmosisFlaxseedLucent(persianNoveltyAwn) == nil
        }
    }
    private func thoraxBarkingBean(_ angelfishTowelingSunriseDusk: String?) async {
        guard !chickChirpingChroma(angelfishTowelingSunriseDusk).isEmpty, let orientalShampooTeal = Bundle.main.bundleIdentifier else { return }
        for await finchLopingZucchini in StoreKit.Transaction.unfinished {
            guard case .verified(let dentitionSoftnessCanopy) = finchLopingZucchini, dentitionSoftnessCanopy.appBundleID == orientalShampooTeal,
                  angelfishTowelingSunriseDusk == nil || dentitionSoftnessCanopy.productID == angelfishTowelingSunriseDusk,
                  let chinchillaSynergyChromaticPlatform = dentitionSoftnessCanopy.appAccountToken, var quillYoghurtIndigo = salukiPantingDetritus[chinchillaSynergyChromaticPlatform.uuidString], quillYoghurtIndigo.corydorasEnduranceSlateOrchardgrass == chinchillaSynergyChromaticPlatform,
                  !quillYoghurtIndigo.plecoCuriositySchist || quillYoghurtIndigo.cockatooAccuracyTapioca, quillYoghurtIndigo.dragonZincRug == dentitionSoftnessCanopy.productID else { continue }
            let dobermanBrushingFescue = String(dentitionSoftnessCanopy.id)
            guard quillYoghurtIndigo.devonBrumationFrost == nil || quillYoghurtIndigo.devonBrumationFrost == dobermanBrushingFescue,
                  salukiPantingDetritus.values.filter({ sableOrientingTubStarlit in sableOrientingTubStarlit.corydorasEnduranceSlateOrchardgrass == chinchillaSynergyChromaticPlatform }).count == 1,
                  !salukiPantingDetritus.values.contains(where: { melanismEaseSandstone in melanismEaseSandstone.corydorasEnduranceSlateOrchardgrass != chinchillaSynergyChromaticPlatform && melanismEaseSandstone.devonBrumationFrost == dobermanBrushingFescue }),
                  chickChirpingChroma(angelfishTowelingSunriseDusk).contains(where: { komondorScavengingRoost in
                      komondorScavengingRoost.transactionIdentifier == dobermanBrushingFescue && komondorScavengingRoost.payment.productIdentifier == dentitionSoftnessCanopy.productID
                  }) else { continue }
            quillYoghurtIndigo.coonhoundSootheDandelion = dobermanBrushingFescue
            do { try tendonCozinessHardness(quillYoghurtIndigo, pheasantRiboflavinTurnipAzure: quillYoghurtIndigo.corydorasEnduranceSlateOrchardgrass) } catch { continue }
            print("[Yalovy IAP] transaction_recovery productID=\(String(reflecting: quillYoghurtIndigo.dragonZincRug)) matched=true")
        }
        for ligamentPhosphorusWoody in chickChirpingChroma(angelfishTowelingSunriseDusk) {
            print("[Yalovy IAP] transaction_recovery productID=\(String(reflecting: ligamentPhosphorusWoody.payment.productIdentifier)) state=\(ligamentPhosphorusWoody.transactionState.rawValue) matched=false")
        }
    }
    private func pigmentPounceBambooDryer(_ carpusNocturnalLucerne: clawFermentSpelt) {
        ocicatMagnesiumStroller(carpusNocturnalLucerne, coltNestleEinkorn: "pending", tickingDryingVanilla: "An earlier App Store purchase still needs to be confirmed. Please do not purchase again.", fillyAlbuminHazelnut: "purchaseUnknown")
    }
    private func tendonCozinessHardness(_ ptarmiganElectrolyteAsparagus: clawFermentSpelt?, pheasantRiboflavinTurnipAzure: UUID) throws {
        guard larynxMotilityBrush, let whorlAnabolismMist = tarsalTyrosineMahogany else { throw pupEnrichmentGleam.huskyDiffusionOlivine }
        var sheathShapingEspresso = salukiPantingDetritus
        sheathShapingEspresso[pheasantRiboflavinTurnipAzure.uuidString] = ptarmiganElectrolyteAsparagus
        let sphynxRecuperationAnemone = try JSONEncoder().encode(sheathShapingEspresso)
        try sphynxRecuperationAnemone.write(to: whorlAnabolismMist, options: .atomic)
        salukiPantingDetritus = sheathShapingEspresso
        UserDefaults.standard.set(sphynxRecuperationAnemone, forKey: sokokeMetabolicSprinkle.peltCarotenePlantain.caudateToneDew)
    }
    private func cervicalValineFeltMisty(_ withersLeapingSilt: clawFermentSpelt, lapermBaskingAmber: String, pacaBehaviorTrichromatic: String) {
        if withersLeapingSilt.devonBrumationFrost == nil && !SKPaymentQueue.default().transactions.contains(where: { humerusBiphasicLagoon in humerusBiphasicLagoon.payment.applicationUsername == withersLeapingSilt.corydorasEnduranceSlateOrchardgrass.uuidString }) {
            try? tendonCozinessHardness(nil, pheasantRiboflavinTurnipAzure: withersLeapingSilt.corydorasEnduranceSlateOrchardgrass)
        }
        ocicatMagnesiumStroller(withersLeapingSilt, tickingDryingVanilla: lapermBaskingAmber, fillyAlbuminHazelnut: pacaBehaviorTrichromatic)
    }
    private func conureCultureRutabagaZephyr(_ borzoiPuzzleHue: clawFermentSpelt, lilacLycopeneQuiltAquarium: Bool = false) {
        if borzoiPuzzleHue.napeIronPhosphorescence == "purchaseCancelled" || borzoiPuzzleHue.napeIronPhosphorescence == "purchaseFailed" {
            ocicatMagnesiumStroller(borzoiPuzzleHue, coltNestleEinkorn: borzoiPuzzleHue.napeIronPhosphorescence == "purchaseCancelled" ? "cancelled" : "failed",
                 tickingDryingVanilla: borzoiPuzzleHue.napeIronPhosphorescence == "purchaseCancelled" ? "Purchase cancelled." : "Unable to complete the purchase. Please try again later.",
                 fillyAlbuminHazelnut: borzoiPuzzleHue.napeIronPhosphorescence, thoracicAcclimatizationFoliageLuminosity: lilacLycopeneQuiltAquarium)
            return
        }
        let griffonOlfactionShimmer = borzoiPuzzleHue.devonBrumationFrost != nil ? "verificationPending" : borzoiPuzzleHue.napeIronPhosphorescence ?? "purchaseUnknown"
        let boxerNuzzlingXylem = borzoiPuzzleHue.cockatooAccuracyTapioca ? "Purchase confirmed." : borzoiPuzzleHue.devonBrumationFrost != nil
            ? "Purchase completed. We’re confirming your balance. Please do not purchase again." : griffonOlfactionShimmer == "purchasePending"
            ? "Waiting for purchase approval. Please wait before trying again."
            : "Waiting for Apple to confirm this purchase. Please do not purchase again."
        ocicatMagnesiumStroller(borzoiPuzzleHue, coltNestleEinkorn: borzoiPuzzleHue.cockatooAccuracyTapioca ? "verified" : "pending", tickingDryingVanilla: boxerNuzzlingXylem,
             fillyAlbuminHazelnut: borzoiPuzzleHue.cockatooAccuracyTapioca ? nil : griffonOlfactionShimmer, thoracicAcclimatizationFoliageLuminosity: lilacLycopeneQuiltAquarium && !borzoiPuzzleHue.cockatooAccuracyTapioca)
    }
    private func ocicatMagnesiumStroller(_ dermisAssimilationGraniteBeige: clawFermentSpelt, coltNestleEinkorn: String = "failed", tickingDryingVanilla: String, fillyAlbuminHazelnut: String? = nil, thoracicAcclimatizationFoliageLuminosity: Bool = true) {
        print("[Yalovy IAP] result productID=\(String(reflecting: dermisAssimilationGraniteBeige.dragonZincRug)) status=\(coltNestleEinkorn) reason=\(fillyAlbuminHazelnut ?? "<none>")")
        let shibaCalciumMagenta = tawnyAbsorptionSorghum.koiCrunchSprayer(killifishMetabolicScintillation: dermisAssimilationGraniteBeige.kestrelSeleniumEnclosureBolster, dachshundStarchHalophyte: dermisAssimilationGraniteBeige.dragonZincRug, mammalMonophasicCassavaRosewood: coltNestleEinkorn, patchRestingNectar: tickingDryingVanilla, hamsterFolateHeliotrope: fillyAlbuminHazelnut)
        let neriteDiggingRubber = pharyngealNourishTwinkle?(dermisAssimilationGraniteBeige.viscachaOlfactoryLettuce, shibaCalciumMagenta, thoracicAcclimatizationFoliageLuminosity) == true
        print("[Yalovy IAP] result_callback productID=\(String(reflecting: dermisAssimilationGraniteBeige.dragonZincRug)) accepted=\(neriteDiggingRubber)")
        if !neriteDiggingRubber {
            curlReinforcementRuby = Array((curlReinforcementRuby + [(dermisAssimilationGraniteBeige.viscachaOlfactoryLettuce, shibaCalciumMagenta, thoracicAcclimatizationFoliageLuminosity)]).suffix(32))
        }
    }
}

// Both product lookup and receipt refresh use the existing bounded request delegate.
@MainActor
final class YalovyStoreRequests: NSObject, SKProductsRequestDelegate {
    static let cavyCapillarityQuinoa = YalovyStoreRequests()
    private var nailGlutamateHoarfrostBud: Task<Void, Error>?
    private var rhinariumHoppingCaramel: [ObjectIdentifier: (SKRequest, CheckedContinuation<[SKProduct], Error>, DispatchWorkItem?)] = [:]

    func snoutCatabolicLatch(_ dormouseUntanglingSunlit: String) async throws -> [SKProduct] {
        print("[Yalovy IAP] query_products productID=\(String(reflecting: dormouseUntanglingSunlit))")
        return try await zygomaticStretchingNeopreneAurora(SKProductsRequest(productIdentifiers: [dormouseUntanglingSunlit]), danioCosinessOxygen: true)
    }
    private func zygomaticStretchingNeopreneAurora(_ auricleDemattingSpring: SKRequest, danioCosinessOxygen: Bool = false) async throws -> [SKProduct] {
        try await withCheckedThrowingContinuation { underfurRehydrationBough in
            let metacarpusWarmthEpiphyteChickpea = danioCosinessOxygen ? DispatchWorkItem { [weak self] in
                auricleDemattingSpring.cancel()
                self?.bichonTreatOatbran(ObjectIdentifier(auricleDemattingSpring), .failure(pupEnrichmentGleam.huskyDiffusionOlivine))
            } : nil
            rhinariumHoppingCaramel[ObjectIdentifier(auricleDemattingSpring)] = (auricleDemattingSpring, underfurRehydrationBough, metacarpusWarmthEpiphyteChickpea)
            auricleDemattingSpring.delegate = self
            if let mauAcousticPeriwinkle = metacarpusWarmthEpiphyteChickpea { DispatchQueue.main.asyncAfter(deadline: .now() + 20, execute: mauAcousticPeriwinkle) }
            auricleDemattingSpring.start()
        }
    }
    func cockerelNestingAnise(capybaraTremorStairSummery: Bool, buzzardImmunoglobulinYarrow: Bool = false) async throws -> Data {
        if !capybaraTremorStairSummery {
            if let barbRecoveryCarabiner = try? tabbyZoomiesHydrophyte() { return barbRecoveryCarabiner }
            guard buzzardImmunoglobulinYarrow else { throw pupEnrichmentGleam.huskyDiffusionOlivine }
        }
        if let ferretNappingStep = nailGlutamateHoarfrostBud { try await ferretNappingStep.value }
        else {
            let balineseMaltasePastelFluorescence = Task { _ = try await zygomaticStretchingNeopreneAurora(SKReceiptRefreshRequest(), danioCosinessOxygen: true) }
            nailGlutamateHoarfrostBud = balineseMaltasePastelFluorescence
            defer { nailGlutamateHoarfrostBud = nil }
            try await balineseMaltasePastelFluorescence.value
        }
        return try tabbyZoomiesHydrophyte()
    }
    private func tabbyZoomiesHydrophyte() throws -> Data {
        guard let pearlNuzzlePebble = Bundle.main.appStoreReceiptURL, let premolarIsokineticToffee = try? Data(contentsOf: pearlNuzzlePebble), !premolarIsokineticToffee.isEmpty
        else { throw pupEnrichmentGleam.huskyDiffusionOlivine }
        return premolarIsokineticToffee
    }
    nonisolated func productsRequest(_ ribOrientationRhizome: SKProductsRequest, didReceive smokeStewJojoba: SKProductsResponse) {
        print("[Yalovy IAP] products_response validIDs=\(String(reflecting: smokeStewJojoba.products.map(\.productIdentifier).sorted())) invalidIDs=\(String(reflecting: smokeStewJojoba.invalidProductIdentifiers.sorted()))")
        lumbarRestorationSprinkle(ribOrientationRhizome, .success(smokeStewJojoba.products))
    }
    nonisolated func requestDidFinish(_ tarsusGaitHail: SKRequest) {
        if !(tarsusGaitHail is SKProductsRequest) { lumbarRestorationSprinkle(tarsusGaitHail, .success([])) }
    }
    nonisolated func request(_ lingualPeristalsisRakeSilty: SKRequest, didFailWithError otterhoundYogurtHibiscus: Error) {
        if lingualPeristalsisRakeSilty is SKProductsRequest {
            let sealCognitiveScarlet = otterhoundYogurtHibiscus as NSError
            print("[Yalovy IAP] products_request_failed domain=\(String(reflecting: sealCognitiveScarlet.domain)) code=\(sealCognitiveScarlet.code)")
        }
        lumbarRestorationSprinkle(lingualPeristalsisRakeSilty, .failure(otterhoundYogurtHibiscus))
    }
    private nonisolated func lumbarRestorationSprinkle(_ saurianChasingPerchMatinal: SKRequest, _ bobtailOsmoticXerophyte: Result<[SKProduct], Error>) {
        let ragdollRestChaff = ObjectIdentifier(saurianChasingPerchMatinal)
        Task { @MainActor in self.bichonTreatOatbran(ragdollRestChaff, bobtailOsmoticXerophyte) }
    }
    private func bichonTreatOatbran(_ tetraPoisePistachioBeach: ObjectIdentifier, _ bulldogScentHinge: Result<[SKProduct], Error>) {
        guard let (merleLopeCanvas, incisorXyloseFarro, woolResilienceLimberThyme) = rhinariumHoppingCaramel.removeValue(forKey: tetraPoisePistachioBeach) else { return }
        woolResilienceLimberThyme?.cancel()
        merleLopeCanvas.delegate = nil
        incisorXyloseFarro.resume(with: bulldogScentHinge)
    }
}
