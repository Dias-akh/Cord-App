import Foundation

// ==========================================
// ЧЕК-ЛИСТ БЕЗОПАСНОСТИ ПО КАТЕГОРИЯМ ТОЧЕК
// ==========================================

// Категория определяется по Peak.imageName (та же классификация,
// что уже используется для иконок на карте: peak_logo, girly_peaks,
// elite_peak, wata, lednik).
struct SafetyChecklist {
    let categoryTitle: String      // Короткое описание сложности, показывается под названием маршрута
    let items: [String]            // Список необходимых вещей
    let warningNote: String?       // Доп. предупреждение для сложных/опасных категорий (nil если не нужно)
}

enum SafetyChecklistProvider {

    static func checklist(for imageName: String) -> SafetyChecklist {
        switch imageName {

        // Лёгкие прогулочные горы/холмы (Еловая, Мохнатка, Тыныштау, Кок Жайлау и т.п.)
        case "girly_peaks":
            return SafetyChecklist(
                categoryTitle: L10n.t("safety.easyWalk"),
                items: L10n.t("safety.easyItems").components(separatedBy: "|"),
                warningNote: nil
            )

        // Обычные пики среднего уровня, 3000–3700 м (Фурманова, Панорама, Чимбулачка, Башута и т.п.)
        case "peak_logo":
            return SafetyChecklist(
                categoryTitle: L10n.t("safety.medium"),
                items: L10n.t("safety.mediumItems").components(separatedBy: "|"),
                warningNote: nil
            )

        // Высотные технические вершины, 4000+ м (Талгар, Титова, Комсомол, Актау, Металлург и т.п.)
        case "elite_peak":
            return SafetyChecklist(
                categoryTitle: L10n.t("safety.technical"),
                items: L10n.t("safety.technicalItems").components(separatedBy: "|"),
                warningNote: L10n.t("safety.technicalWarning")
            )

        // Водопады — лёгкие прогулочные локации
        case "wata":
            return SafetyChecklist(
                categoryTitle: L10n.t("safety.waterfall"),
                items: L10n.t("safety.waterfallItems").components(separatedBy: "|"),
                warningNote: nil
            )

        // Ледники — повышенный риск (трещины, лёд)
        case "lednik":
            return SafetyChecklist(
                categoryTitle: L10n.t("safety.glacier"),
                items: L10n.t("safety.glacierItems").components(separatedBy: "|"),
                warningNote: L10n.t("safety.glacierWarning")
            )

        // На всякий случай — дефолт для новых категорий, которых пока нет в списке
        default:
            return SafetyChecklist(
                categoryTitle: L10n.t("safety.route"),
                items: L10n.t("safety.defaultItems").components(separatedBy: "|"),
                warningNote: nil
            )
        }
    }
}
