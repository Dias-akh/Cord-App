//
//  MultiPeakStoryView.swift
//  Карточка "Мульти-поход / Траверс" — вертикальный таймлайн пиков за 24ч + суммарная статистика.
//  Рендерится в 1080x1920 через StoryRenderer.
//

import SwiftUI

struct MultiPeakStoryView: View {
    let peaks: [ConqueredPeak]        // ожидается 2-6 пиков, отсортированных по времени
    let stats: HikeSession
    var backgroundImage: UIImage?

    private let accent = Color(red: 0.2, green: 0.8, blue: 0.5)

    var body: some View {
        ZStack {
            backgroundLayer

            VStack(spacing: 0) {
                header
                    .padding(.top, 80)

                timeline
                    .padding(.top, 30)

                Spacer(minLength: 20)

                statsCard

                BrandingFooterView(accent: accent)
            }
            .padding(.horizontal, 64)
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
                    colors: [Color.black.opacity(0.25), Color.black.opacity(0.85)],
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
        VStack(spacing: 16) {
            Text("ТРАВЕРС ЗАВЕРШЁН")
                .font(.system(size: 26, weight: .heavy))
                .tracking(5)
                .foregroundColor(accent)

            Text("\(peaks.count) ПИКОВ ЗА ДЕНЬ")
                .font(.system(size: 56, weight: .black))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .shadow(color: .black.opacity(0.4), radius: 10, y: 4)
        }
    }

    // MARK: - Таймлайн

    private var timeline: some View {
        VStack(spacing: 0) {
            ForEach(Array(peaks.enumerated()), id: \.element.id) { index, peak in
                HStack(alignment: .top, spacing: 20) {
                    VStack(spacing: 0) {
                        Circle()
                            .fill(accent)
                            .frame(width: 18, height: 18)
                            .overlay(Circle().stroke(Color.white.opacity(0.6), lineWidth: 2))
                        if index < peaks.count - 1 {
                            Rectangle()
                                .fill(Color.white.opacity(0.25))
                                .frame(width: 2)
                                .frame(minHeight: 46)
                        }
                    }
                    .padding(.top, 6)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(peak.name)
                            .font(.system(size: 26, weight: .bold))
                            .foregroundColor(.white)
                        HStack(spacing: 10) {
                            Text("\(peak.elevation) м")
                                .foregroundColor(accent)
                                .fontWeight(.semibold)
                            Text(timeString(peak.reachedTimestamp))
                                .foregroundColor(.white.opacity(0.5))
                        }
                        .font(.system(size: 18))
                    }
                    .padding(.bottom, 22)

                    Spacer()
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.white.opacity(0.15), lineWidth: 1)
        )
        // При 6 пиках карточка становится высокой — таймлайн ужимает Spacer ниже.
        // Если понадобится страховка от переполнения холста 1920pt, можно добавить
        // .frame(maxHeight: 900) и убрать лишние отступы у statsCard/header.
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
        .padding(.vertical, 30)
        .background(
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .stroke(Color.white.opacity(0.18), lineWidth: 1)
        )
        .padding(.top, 24)
        .padding(.bottom, 24)
    }

    private func statItem(icon: String, value: String, label: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundColor(accent)
            Text(value)
                .font(.system(size: 26, weight: .bold))
                .foregroundColor(.white)
            Text(label)
                .font(.system(size: 13, weight: .semibold))
                .tracking(2)
                .foregroundColor(.white.opacity(0.55))
        }
        .frame(maxWidth: .infinity)
    }

    private var divider: some View {
        Rectangle().fill(Color.white.opacity(0.15)).frame(width: 1, height: 50)
    }

    // MARK: - Форматирование

    private func timeString(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }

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
