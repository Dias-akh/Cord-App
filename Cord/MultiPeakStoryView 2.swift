import SwiftUI

struct MultiPeakStoryView: View {
    let peaks: [ConqueredPeak]
    let stats: HikeSession
    var backgroundImage: UIImage?

    private let accent = Color(red: 0.2, green: 0.8, blue: 0.5)

    var body: some View {
        ZStack {
            backgroundLayer

            VStack {
                HStack {
                    Spacer()
                    routeStatsOverlay
                }
                .padding(.top, 100)
                .padding(.trailing, 56)

                Spacer()

                VStack(alignment: .leading, spacing: 18) {
                    peaksInfo
                    BrandingFooterView(accent: accent)
                }
                .padding(.horizontal, 56)
                .padding(.bottom, 64)
            }
        }
        .frame(width: 1080, height: 1920)
    }

    // MARK: - Фон: фото на весь холст

    private var backgroundLayer: some View {
        ZStack {
            if let backgroundImage {
                Image(uiImage: backgroundImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 1080, height: 1920)
                    .clipped()
            } else {
                LinearGradient(
                    colors: [Color(red: 0.05, green: 0.08, blue: 0.1), Color(red: 0.02, green: 0.15, blue: 0.12)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                )
            }

            LinearGradient(
                colors: [.clear, .clear, Color.black.opacity(0.6)],
                startPoint: .top, endPoint: .bottom
            )
        }
        .ignoresSafeArea()
    }

    // MARK: - Верхний правый угол: лого + суммарные дистанция/набор/время + трек всех пиков

    private var routeStatsOverlay: some View {
        VStack(alignment: .trailing, spacing: 16) {
            HStack(spacing: 8) {
                Image(systemName: "mountain.2.fill")
                    .font(.system(size: 18, weight: .black))
                Text("CORD")
                    .font(.system(size: 30, weight: .black))
                    .tracking(3)
            }
            .foregroundColor(.white)

            VStack(alignment: .trailing, spacing: 14) {
                statLine(label: L10n.t("story.distance"), value: formattedDistance)
                statLine(label: L10n.t("story.elevationGain"), value: L10n.formatted("map.meters", stats.totalElevationGain))
                statLine(label: L10n.t("story.time"), value: formattedDuration)
            }

            if !routePoints.isEmpty {
                ZStack {
                    RoutePathShape(points: routePoints)
                        .stroke(Color.white, style: StrokeStyle(lineWidth: 9, lineCap: .round, lineJoin: .round))
                    RoutePathShape(points: routePoints)
                        .stroke(Color(red: 0.99, green: 0.15, blue: 0.15), style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round))
                }
                .frame(width: 220, height: 260)
                .padding(.top, 4)
            }
        }
        .shadow(color: .black.opacity(0.55), radius: 10, y: 3)
    }

    private func statLine(label: String, value: String) -> some View {
        VStack(alignment: .trailing, spacing: 4) {
            Text(label)
                .font(.system(size: 17, weight: .bold))
                .tracking(1.5)
                .foregroundColor(.white.opacity(0.9))
            Text(value)
                .font(.system(size: 42, weight: .heavy))
                .foregroundColor(.white)
        }
    }

    // MARK: - Список пиков (низ слева, без карточки)

    private var peaksInfo: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(L10n.t("story.traverseComplete"))
                .font(.system(size: 20, weight: .heavy))
                .tracking(4)
                .foregroundColor(accent)

            Text(L10n.formatted("story.peaksPerDay", peaks.count))
                .font(.system(size: 40, weight: .black))
                .foregroundColor(.white)

            VStack(alignment: .leading, spacing: 4) {
                ForEach(peaks) { peak in
                    Text(L10n.place(peak.name) + " · " + L10n.formatted("map.meters", peak.elevation))
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white.opacity(0.85))
                        .lineLimit(1)
                }
            }
            .padding(.top, 4)
        }
        .shadow(color: .black.opacity(0.5), radius: 8, y: 3)
    }

    // MARK: - Общий трек всех маршрутов за день

    private var routePoints: [CGPoint] {
        let allCoordinates = peaks.flatMap { peak in
            TrailsData.all.first(where: { $0.targetPeakName == peak.name })?.lineCoordinates ?? []
        }
        return RouteSketch.normalizedPoints(from: allCoordinates)
    }

    // MARK: - Форматирование

    private var formattedDuration: String {
        let hours = Int(stats.totalDuration) / 3600
        let minutes = (Int(stats.totalDuration) % 3600) / 60
        return L10n.formatted("story.durationFormat", hours, minutes)
    }

    private var formattedDistance: String {
        L10n.formatted("map.km", stats.totalDistance / 1000)
    }
}

// MARK: - Preview

#Preview("Траверс — 4 пика") {
    let now = Date()
    let peaks = [
        ConqueredPeak(name: "Пик Чимбулачка", elevation: 3450, latitude: 43.124, longitude: 77.116, reachedTimestamp: now.addingTimeInterval(-6 * 3600)),
        ConqueredPeak(name: "Пик Башута", elevation: 3355, latitude: 43.135, longitude: 77.115, reachedTimestamp: now.addingTimeInterval(-4 * 3600)),
        ConqueredPeak(name: "Пик Кумбель", elevation: 3180, latitude: 43.120, longitude: 77.030, reachedTimestamp: now.addingTimeInterval(-2 * 3600)),
        ConqueredPeak(name: "Пик Эдельвейс", elevation: 3605, latitude: 43.107, longitude: 77.102, reachedTimestamp: now)
    ]
    let stats = HikeSession(
        peaks: peaks,
        totalDistance: 21500,
        totalElevationGain: 2340,
        totalDuration: 9 * 3600 + 15 * 60
    )

    MultiPeakStoryView(peaks: peaks, stats: stats, backgroundImage: nil)
        .scaleEffect(0.33)
        .frame(width: 1080 * 0.33, height: 1920 * 0.33)
}
