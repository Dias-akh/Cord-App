import SwiftUI
import CoreLocation

/// Небольшой квадрат с иконкой погоды для той точки, на которую смотрит центр карты.
/// Погода перезапрашивается при заметном смещении центра; по нажатию открывается
/// тот же полный раздел погоды, что и при просмотре погоды на пике.
struct MapCenterWeatherControl: View {
    let center: CLLocationCoordinate2D

    @StateObject private var weather = WeatherManager()
    @State private var showDetails = false
    @State private var lastFetched: CLLocationCoordinate2D?

    /// Ключ для .onChange: центр обновляется только по окончании жеста, поэтому
    /// огрубление до ~0.001° достаточно, чтобы не триггерить лишних перерисовок.
    private var centerKey: String {
        String(format: "%.3f,%.3f", center.latitude, center.longitude)
    }

    private var todayForecast: DailyForecast? { weather.forecasts.first }

    var body: some View {
        Button {
            showDetails = true
        } label: {
            VStack(spacing: 2) {
                if let icon = todayForecast?.icon {
                    Image(systemName: icon)
                        .symbolRenderingMode(.multicolor)
                        .font(.system(size: 22))
                } else {
                    Image(systemName: "cloud.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.white.opacity(0.5))
                }

                if let maxTemp = todayForecast?.maxTemp {
                    Text("\(maxTemp)°")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white)
                }
            }
            .frame(width: 54, height: 54)
            .background(Color.black.opacity(0.6))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
            )
            .overlay(alignment: .topTrailing) {
                if weather.isLoading && weather.dayDetails.isEmpty {
                    ProgressView()
                        .scaleEffect(0.55)
                        .tint(.white)
                        .padding(3)
                }
            }
            .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 3)
        }
        .buttonStyle(.plain)
        .disabled(weather.dayDetails.isEmpty)
        .onAppear { fetchIfNeeded() }
        .onChange(of: centerKey) { _, _ in fetchIfNeeded() }
        .sheet(isPresented: $showDetails) {
            WeatherDetailsSheetView(
                peakName: L10n.t("weather.atCenter"),
                days: weather.dayDetails,
                uvBoostPercent: weather.uvBoostPercent
            )
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
    }

    private func fetchIfNeeded() {
        if let last = lastFetched {
            let a = CLLocation(latitude: last.latitude, longitude: last.longitude)
            let b = CLLocation(latitude: center.latitude, longitude: center.longitude)
            // Не дёргаем API на мелкие сдвиги карты.
            guard a.distance(from: b) > 2000 else { return }
        }
        lastFetched = center
        weather.fetchWeather(lat: center.latitude, lon: center.longitude)
    }
}
