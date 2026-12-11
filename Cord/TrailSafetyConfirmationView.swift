import SwiftUI
import CoreLocation

struct TrailSafetyConfirmationView: View {
    let peak: Peak
    let route: Trail
    let onConfirm: () -> Void

    @Environment(\.dismiss) private var dismiss

    private var checklist: SafetyChecklist {
        SafetyChecklistProvider.checklist(for: peak.imageName)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {

                // Заголовок
                VStack(alignment: .leading, spacing: 6) {
                    Text(route.localizedName)
                        .font(.title3.bold())
                    Text(checklist.categoryTitle)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                // Дисклеймер об ответственности
                VStack(alignment: .leading, spacing: 8) {
                    Label(L10n.t("safety.responsibility"), systemImage: "exclamationmark.triangle.fill")
                        .font(.headline)
                        .foregroundColor(.orange)

                    Text(L10n.t("safety.disclaimer"))
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
                .padding(14)
                .background(Color.orange.opacity(0.12))
                .cornerRadius(12)

                // Доп. предупреждение для сложных категорий (elite_peak, lednik)
                if let warning = checklist.warningNote {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "exclamationmark.octagon.fill")
                            .foregroundColor(.red)
                        Text(warning)
                            .font(.footnote.bold())
                    }
                    .padding(14)
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(12)
                }

                // Чек-лист вещей
                VStack(alignment: .leading, spacing: 14) {
                    Text(L10n.t("safety.checkBeforeStart"))
                        .font(.headline)

                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(checklist.items, id: \.self) { item in
                            HStack(alignment: .top, spacing: 10) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                                    .font(.system(size: 16))
                                Text(item)
                                    .font(.subheadline)
                            }
                        }
                    }
                }

                // Кнопки
                VStack(spacing: 12) {
                    Button(action: {
                        dismiss()
                        onConfirm()
                    }) {
                        Text(L10n.t("safety.readyStart"))
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.green)
                            .cornerRadius(14)
                    }

                    Button(action: {
                        dismiss()
                    }) {
                        Text(L10n.t("common.cancel"))
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.top, 4)
            }
            .padding(20)
        }
    }
}

#Preview {
    TrailSafetyConfirmationView(
        peak: Peak(name: "Гора Фурманова 3053м", coordinate: .init(latitude: 43.149454, longitude: 77.116492), imageName: "peak_logo"),
        route: TrailsData.all[0],
        onConfirm: {}
    )
}

/// Лист «Что взять»: список снаряжения для пика (и маршрута, если он выбран), без кнопки старта.
struct WhatToTakeSheetView: View {
    let peak: Peak
    let route: Trail?

    @Environment(\.dismiss) private var dismiss

    private var checklist: SafetyChecklist {
        SafetyChecklistProvider.checklist(for: peak.imageName)
    }

    /// Часы похода для автомаршрута (иначе nil).
    private var hours: Double? { route?.estimatedHours }
    /// Высота пика в метрах.
    private var peakMeters: Int { PeakElevationParser.parse(from: peak.name) ?? 0 }
    /// Акклиматизационные дни (пик выше 4500 м).
    private var acclimDays: Int { AutoRouteBuilder.acclimDays(peakMeters: peakMeters) }
    /// Ходовые дни с учётом сезонной длины дня (12 ч лето / 9 ч зима).
    private var hikingDays: Int { AutoRouteBuilder.tripDays(hours: hours ?? 0) }
    /// Всего дней: ходовые + акклиматизационные.
    private var days: Int { hikingDays + acclimDays }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {

                // Заголовок
                VStack(alignment: .leading, spacing: 6) {
                    Text(L10n.t("safety.whatToTakeTitle"))
                        .font(.title3.bold())
                    Text(route?.localizedName ?? peak.localizedName)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text(checklist.categoryTitle)
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }

                // Акклиматизация обязательна для пиков выше 4500 м.
                if acclimDays > 0 {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "lungs.fill")
                            .foregroundColor(.red)
                        Text(L10n.formatted("safety.acclimWarning", acclimDays))
                            .font(.footnote.bold())
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.red.opacity(0.12))
                    .cornerRadius(12)
                }

                // Серьёзный маршрут (от 12 часов) — красное предупреждение.
                if let h = hours, h >= 12 {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.red)
                        Text(L10n.t("safety.alpineWarning"))
                            .font(.footnote.bold())
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.red.opacity(0.12))
                    .cornerRadius(12)
                }

                // Запас еды и воды для длинных выходов (и высоких пиков с акклиматизацией).
                if (hours ?? 0) >= 8 || acclimDays > 0 {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(L10n.t("safety.provisionsTitle"))
                            .font(.headline)
                        HStack(spacing: 10) {
                            provisionChip(icon: "calendar", text: L10n.formatted("safety.provisionsDays", days))
                            provisionChip(icon: "drop.fill", text: L10n.formatted("safety.provisionsWater", days * 3))
                            provisionChip(icon: "fork.knife", text: L10n.formatted("safety.provisionsFood", days * 3000))
                        }
                        if acclimDays > 0 {
                            Text(L10n.formatted("safety.provisionsAcclimNote", hikingDays, acclimDays))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }

                // Доп. предупреждение для сложных категорий
                if let warning = checklist.warningNote {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "exclamationmark.octagon.fill")
                            .foregroundColor(.red)
                        Text(warning)
                            .font(.footnote.bold())
                    }
                    .padding(14)
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(12)
                }

                // Чек-лист вещей
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(checklist.items, id: \.self) { item in
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                                .font(.system(size: 16))
                            Text(item)
                                .font(.subheadline)
                        }
                    }
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func provisionChip(icon: String, text: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundColor(.green)
            Text(text)
                .font(.caption.bold())
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color.primary.opacity(0.06))
        .cornerRadius(12)
    }
}
