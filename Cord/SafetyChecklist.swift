import Foundation
struct SafetyChecklist {
    let categoryTitle: String
    let items: [String]
    let warningNote: String?
}

enum SafetyChecklistProvider {

    static func checklist(for imageName: String) -> SafetyChecklist {
        switch imageName {

        case "girly_peaks":
            return SafetyChecklist(
                categoryTitle: L10n.t("safety.easyWalk"),
                items: L10n.t("safety.easyItems").components(separatedBy: "|"),
                warningNote: nil
            )
        case "peak_logo":
            return SafetyChecklist(
                categoryTitle: L10n.t("safety.medium"),
                items: L10n.t("safety.mediumItems").components(separatedBy: "|"),
                warningNote: nil
            )

        case "elite_peak":
            return SafetyChecklist(
                categoryTitle: L10n.t("safety.technical"),
                items: L10n.t("safety.technicalItems").components(separatedBy: "|"),
                warningNote: L10n.t("safety.technicalWarning")
            )

        case "wata":
            return SafetyChecklist(
                categoryTitle: L10n.t("safety.waterfall"),
                items: L10n.t("safety.waterfallItems").components(separatedBy: "|"),
                warningNote: nil
            )

        case "lednik":
            return SafetyChecklist(
                categoryTitle: L10n.t("safety.glacier"),
                items: L10n.t("safety.glacierItems").components(separatedBy: "|"),
                warningNote: L10n.t("safety.glacierWarning")
            )
        default:
            return SafetyChecklist(
                categoryTitle: L10n.t("safety.route"),
                items: L10n.t("safety.defaultItems").components(separatedBy: "|"),
                warningNote: nil
            )
        }
    }
}
