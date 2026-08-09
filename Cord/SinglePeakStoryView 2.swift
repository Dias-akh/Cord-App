import SwiftUI

struct SinglePeakStoryView: View {
    let peak: ConqueredPeak
    let stats: HikeSession
    var backgroundImage: UIImage?

    private let accent = Color(red: 0.2, green: 0.8, blue: 0.5)

    var body: some View {
        ZStack {
            backgroundLayer

            VStack {
                header
                Spacer()
                statsCard
                BrandingFooterView(accent: accent)
            }
            .padding(.horizontal, 64)
            .padding(.top, 90)
            .padding(.bottom, 70)
        }
        .frame(width: 1080, height: 1920)
    }

    // MARK: - Фон

    private var backgroundLayer: some View {
        ZStack {
            if let backgroundImage {
                Image(uiImage: backgroundImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 1080, height: 1920)
                    .clipped()
                LinearGradient(
                    colors: [Color.black.opacity(0.15), Color.black.opacity(0.75)],
                    startPoint: .top, endPoint: .bottom
                )
            } else {
                LinearGradient(
                    colors: [Color(red: 0.05, green: 0.08, blue: 0.1), Color(red: 0.02, green: 0.15, blue: 0.12)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                )
            }
        }
        .ignoresSafeArea()
    }

    // MARK: - Заголовок

    private var header: some View {
        VStack(spacing: 20) {
            Text("ПИК ПОКОРЁН")
                .font(.system(size: 28, weight: .heavy))
                .tracking(6)
                .foregroundColor(accent)

            Text(peak.name)
                .font(.system(size: 72, weight: .black))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .shadow(color: .black.opacity(0.4), radius: 10, y: 4)

            HStack(spacing: 8) {
                Image(systemName: "mountain.2.fill")
                Text("\(peak.elevation) м")
                    .font(.system(size: 34, weight: .bold))
            }
            .foregroundColor(.white.opacity(0.9))
        }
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
        .padding(.vertical, 34)
        .background(
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .stroke(Color.white.opacity(0.18), lineWidth: 1)
        )
        .padding(.bottom, 40)
    }

    private func statItem(icon: String, value: String, label: String) -> some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 26))
                .foregroundColor(accent)
            Text(value)
                .font(.system(size: 30, weight: .bold))
                .foregroundColor(.white)
            Text(label)
                .font(.system(size: 15, weight: .semibold))
                .tracking(2)
                .foregroundColor(.white.opacity(0.55))
        }
        .frame(maxWidth: .infinity)
    }

    private var divider: some View {
        Rectangle()
            .fill(Color.white.opacity(0.15))
            .frame(width: 1, height: 60)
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

    // Реальный холст — 1080x1920pt, поэтому уменьшаем превью в 3 раза,
    // иначе оно не влезет в канвас Xcode целиком.
    SinglePeakStoryView(peak: peak, stats: stats, backgroundImage: nil)
        .scaleEffect(0.33)
        .frame(width: 1080 * 0.33, height: 1920 * 0.33)
}
