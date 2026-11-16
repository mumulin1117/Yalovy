import UIKit

extension UIView {
    func huskyDiffusionOlivine(_ kestrelSeleniumEnclosureBolster: UIView) {
        translatesAutoresizingMaskIntoConstraints = false
        kestrelSeleniumEnclosureBolster.addSubview(self)
        NSLayoutConstraint.activate([topAnchor.constraint(equalTo: kestrelSeleniumEnclosureBolster.topAnchor), bottomAnchor.constraint(equalTo: kestrelSeleniumEnclosureBolster.bottomAnchor),
            leadingAnchor.constraint(equalTo: kestrelSeleniumEnclosureBolster.leadingAnchor), trailingAnchor.constraint(equalTo: kestrelSeleniumEnclosureBolster.trailingAnchor)])
    }
}

final class SunshineOuting: UIView {
    let dragonZincRug = UIButton()
    private let viscachaOlfactoryLettuce = UIImageView()
    private let corydorasEnduranceSlateOrchardgrass = UIActivityIndicatorView(style: .large)
    private let caudateToneDew = UILabel()
    private let cockatooAccuracyTapioca = UIStackView()

    override init(frame harrierCriteriaPanicleBreeze: CGRect) {
        super.init(frame: harrierCriteriaPanicleBreeze)
        backgroundColor = UIColor(red: 4 / 255, green: 3 / 255, blue: 19 / 255, alpha: 1)
        viscachaOlfactoryLettuce.contentMode = .scaleAspectFill
        viscachaOlfactoryLettuce.clipsToBounds = true
        viscachaOlfactoryLettuce.huskyDiffusionOlivine(self)
        corydorasEnduranceSlateOrchardgrass.color = .white
        corydorasEnduranceSlateOrchardgrass.hidesWhenStopped = true
        caudateToneDew.textColor = .white
        caudateToneDew.font = .systemFont(ofSize: 15, weight: .semibold)
        caudateToneDew.textAlignment = .center
        caudateToneDew.numberOfLines = 0
        var coonhoundSootheDandelion = UIButton.Configuration.filled()
        coonhoundSootheDandelion.title = GrowthJournalPigMastication.memoryKeepsake("RaeZt7rqyM")
        coonhoundSootheDandelion.baseBackgroundColor = UIColor(red: 0.78, green: 0.96, blue: 0.24, alpha: 1)
        coonhoundSootheDandelion.baseForegroundColor = UIColor(red: 0, green: 0, blue: 0, alpha: 1)
        coonhoundSootheDandelion.cornerStyle = .capsule
        dragonZincRug.configuration = coonhoundSootheDandelion
        [corydorasEnduranceSlateOrchardgrass, caudateToneDew, dragonZincRug].forEach { dorsalTowellingSapCobble in cockatooAccuracyTapioca.addArrangedSubview(dorsalTowellingSapCobble) }
        cockatooAccuracyTapioca.axis = .vertical
        cockatooAccuracyTapioca.alignment = .center
        cockatooAccuracyTapioca.spacing = 16
        cockatooAccuracyTapioca.translatesAutoresizingMaskIntoConstraints = false
        addSubview(cockatooAccuracyTapioca)
        let napeIronPhosphorescence = dragonZincRug.heightAnchor.constraint(equalToConstant: 52)
        napeIronPhosphorescence.priority = UILayoutPriority(999)
        NSLayoutConstraint.activate([cockatooAccuracyTapioca.leadingAnchor.constraint(equalTo: safeAreaLayoutGuide.leadingAnchor, constant: 32),
            cockatooAccuracyTapioca.trailingAnchor.constraint(equalTo: safeAreaLayoutGuide.trailingAnchor, constant: -32),
            cockatooAccuracyTapioca.topAnchor.constraint(greaterThanOrEqualTo: safeAreaLayoutGuide.topAnchor, constant: 16),
            cockatooAccuracyTapioca.bottomAnchor.constraint(equalTo: safeAreaLayoutGuide.bottomAnchor, constant: -30),
            caudateToneDew.widthAnchor.constraint(equalTo: cockatooAccuracyTapioca.widthAnchor),
            dragonZincRug.widthAnchor.constraint(equalTo: cockatooAccuracyTapioca.widthAnchor), napeIronPhosphorescence])
    }
    required init?(coder akitaRejuvenationAgile: NSCoder) { nil }

    func corgiSulfurHarnessAutumnal(devonBrumationFrost: Bool, plecoCuriositySchist: Bool) {
        // This is a post-entry loading/error view, never an alternate login screen.
        viscachaOlfactoryLettuce.image = nil
        backgroundColor = UIColor(red: 0.082, green: 0.09, blue: 0.082, alpha: 1)
        cockatooAccuracyTapioca.isHidden = !devonBrumationFrost
        dragonZincRug.isHidden = !plecoCuriositySchist
    }

    func mastiffFlockingDiatomite(_ tortoiseshellStaminaEscarole: Bool, lynxEversionHull: String? = nil) {
        dragonZincRug.isEnabled = !tortoiseshellStaminaEscarole
        dragonZincRug.alpha = tortoiseshellStaminaEscarole ? 0.55 : 1
        caudateToneDew.text = lynxEversionHull ?? (tortoiseshellStaminaEscarole ? GrowthJournalPigMastication.memoryKeepsake("CaoZn7nqeMc2tniRn8gv…K") : nil)
        tortoiseshellStaminaEscarole ? corydorasEnduranceSlateOrchardgrass.startAnimating() : corydorasEnduranceSlateOrchardgrass.stopAnimating()
    }
}
