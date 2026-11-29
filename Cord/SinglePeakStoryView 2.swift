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
                HStack {
                    Spacer()
                    routeStatsOverlay
                }
                .padding(.top, 100)
                .padding(.trailing, 56)

                Spacer()

                VStack(alignment: .leading, spacing: 18) {
                    peakInfo
                    BrandingFooterView(accent: accent)
                }
                .padding(.horizontal, 56)
                .padding(.bottom, 64)
            }
        }
        .frame(width: 1080, height: 1920)
    }

    // MARK: - Фон: фото на весь холст, без рамок и скруглений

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
                colors: [Color.black.opacity(0.45), .clear, .clear, Color.black.opacity(0.6)],
                startPoint: .top, endPoint: .bottom
            )
        }
        .ignoresSafeArea()
    }

    // MARK: - Верхний правый угол: лого + дистанция/набор/время + мини-трек

    private var routeStatsOverlay: some View {
        VStack(alignment: .trailing, spacing: 16) {
            HStack(spacing: 8) {
                Image(systemName: "mountain.2.fill")
                    .font(.system(size: 18, weight: .black))
                Text("CORD")
                    .font(.system(size: 24, weight: .black))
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
        VStack(alignment: .trailing, spacing: 2) {
            Text(label)
                .font(.system(size: 14, weight: .semibold))
                .tracking(1.5)
                .foregroundColor(.white.opacity(0.8))
            Text(value)
                .font(.system(size: 34, weight: .heavy))
                .foregroundColor(.white)
        }
    }

    // MARK: - Название пика и высота (низ слева)

    private var peakInfo: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(L10n.t("story.conquered"))
                .font(.system(size: 24, weight: .heavy))
                .tracking(4)
                .foregroundColor(accent)

            Text(L10n.place(peak.name))
                .font(.system(size: 52, weight: .black))
                .foregroundColor(.white)
                .lineLimit(2)
                .minimumScaleFactor(0.6)

            HStack(spacing: 8) {
                Image(systemName: "mountain.2.fill")
                Text(L10n.formatted("map.meters", peak.elevation))
                    .fontWeight(.bold)
            }
            .font(.system(size: 30))
            .foregroundColor(.white.opacity(0.95))
        }
        .shadow(color: .black.opacity(0.5), radius: 8, y: 3)
    }

    // MARK: - Трек маршрута, ведущего к этому пику

    private var routePoints: [CGPoint] {
        let coordinates = TrailsData.all.first(where: { $0.targetPeakName == peak.name })?.lineCoordinates ?? []
        return RouteSketch.normalizedPoints(from: coordinates)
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
