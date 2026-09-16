import SwiftUI

struct SinglePeakStoryView: View {
    let peak: ConqueredPeak
    let stats: HikeSession
    var backgroundImage: UIImage?

    private let accent = Color(red: 0.2, green: 0.8, blue: 0.5)

    private let cardWidth: CGFloat = 984   // 1080 - 2*48 отступов
    private let photoHeight: CGFloat = 1300

    var body: some View {
        ZStack {
            Color(red: 0.05, green: 0.05, blue: 0.05)
                .ignoresSafeArea()

            VStack(spacing: 28) {
                photoCard
                statsCard
                BrandingFooterView(accent: accent)
            }
            .padding(.horizontal, 48)
            .padding(.top, 130)
            .padding(.bottom, 60)
        }
        .frame(width: 1080, height: 1920)
    }

    // MARK: - Фото с названием и высотой поверх

    private var photoCard: some View {
        ZStack(alignment: .bottomLeading) {
            Group {
                if let backgroundImage {
                    Image(uiImage: backgroundImage)
                        .resizable()
                        .scaledToFill()
                } else {
                    LinearGradient(
                        colors: [Color(red: 0.05, green: 0.08, blue: 0.1), Color(red: 0.02, green: 0.15, blue: 0.12)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                }
            }
            .frame(width: cardWidth, height: photoHeight)
            .clipped()

            // Градиент только снизу — чтобы фото оставалось максимально "чистым"
            LinearGradient(
                colors: [.clear, .clear, Color.black.opacity(0.35), Color.black.opacity(0.8)],
                startPoint: .top, endPoint: .bottom
            )
            .frame(width: cardWidth, height: photoHeight)

            VStack(alignment: .leading, spacing: 12) {
                Text("ПИК ПОКОРЁН")
                    .font(.system(size: 22, weight: .heavy))
                    .tracking(4)
                    .foregroundColor(accent)

                Text(peak.name)
                    .font(.system(size: 48, weight: .black))
                    .foregroundColor(.white)
                    .lineLimit(2)
                    .minimumScaleFactor(0.6)
                    .shadow(color: .black.opacity(0.5), radius: 8, y: 3)

                HStack(spacing: 8) {
                    Image(systemName: "mountain.2.fill")
                    Text("\(peak.elevation) м")
                        .fontWeight(.bold)
                }
                .font(.system(size: 28))
                .foregroundColor(.white.opacity(0.95))
            }
            .padding(36)
        }
        .frame(width: cardWidth, height: photoHeight)
        .clipShape(RoundedRectangle(cornerRadius: 40, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 40, style: .continuous)
                .stroke(Color.white.opacity(0.12), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.4), radius: 24, y: 10)
    }

    // MARK: - Плашка статистики

    private var statsCard: some View {
        HStack(spacing: 0) {
            statItem(icon: "clock.fill", value: formattedDuration, label: "ВРЕМЯ")
            divider
            statItem(icon: "arrow.up.right", value: "\(stats.totalElevationGain) м", label: "НАБОР")
            divider
            statItem(icon: "point.topleft.down.curvedto.point.bottomright.up", value: formattedDistance, label: "ДИСТАНЦИЯ")
        }
        .padding(.vertical, 28)
        .background(
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .stroke(Color.white.opacity(0.18), lineWidth: 1)
        )
    }

    private func statItem(icon: String, value: String, label: String) -> some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(accent)
            Text(value)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.white)
            Text(label)
                .font(.system(size: 14, weight: .semibold))
                .tracking(2)
                .foregroundColor(.white.opacity(0.55))
        }
        .frame(maxWidth: .infinity)
    }

    private var divider: some View {
        Rectangle()
            .fill(Color.white.opacity(0.15))
            .frame(width: 1, height: 54)
    }

    // MARK: - Форматирование

    private var formattedDuration: String {
        let hours = Int(stats.totalDuration) / 3600
        let minutes = (Int(stats.totalDuration) % 3600) / 60
        return String(format: "%dч %02dм", hours, minutes)
    }

    private var formattedDistance: String {
        String(format: "%.1f км", stats.totalDistance / 1000)
    }
}

// MARK: - Preview

#Preview("Одиночный пик") {
    let peak = ConqueredPeak(
        name: "Пик Талгар",
        elevation: 5017,
        latitude: 43.120223,
        longitude: 77.339683,
        reachedTimestamp: Date()
    )
    let stats = HikeSession(
        peaks: [peak],
        totalDistance: 8400,
        totalElevationGain: 1180,
        totalDuration: 5 * 3600 + 40 * 60
    )

    SinglePeakStoryView(peak: peak, stats: stats, backgroundImage: nil)
        .scaleEffect(0.33)
        .frame(width: 1080 * 0.33, height: 1920 * 0.33)
}
