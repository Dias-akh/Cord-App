import SwiftUI
import CoreLocation

// ==========================================
// ЭКРАН ПОДТВЕРЖДЕНИЯ ПЕРЕД СТАРТОМ МАРШРУТА
// ==========================================

// Показывается по кнопке "Старт" в карточке маршрута.
// Содержит дисклеймер об ответственности пользователя
// и чек-лист необходимых вещей, подобранный под категорию точки.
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
                    Text(route.name)
                        .font(.title3.bold())
                    Text(checklist.categoryTitle)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                // Дисклеймер об ответственности
                VStack(alignment: .leading, spacing: 8) {
                    Label("Ответственность за безопасность", systemImage: "exclamationmark.triangle.fill")
                        .font(.headline)
                        .foregroundColor(.orange)

                    Text("Маршрут проходит в условиях природного рельефа, погода в горах может меняться быстро и без предупреждения. Начиная маршрут, вы подтверждаете, что оцениваете свои силы самостоятельно и несёте личную ответственность за собственную безопасность.")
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
                    Text("Проверьте перед стартом")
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
                        Text("Я готов(а), начать маршрут")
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
                        Text("Отмена")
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
