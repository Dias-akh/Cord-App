import SwiftUI

// MARK: - Хелперы форматирования

private enum WX {
    static func deg(_ v: Double?) -> String {
        guard let v else { return "—" }
        return "\(Int(v.rounded()))°"
    }

    static func val(_ v: Double?, _ format: String, _ unit: String = "") -> String {
        guard let v else { return "—" }
        return String(format: format, v) + unit
    }

    static func visibility(_ v: Double?) -> String {
        guard let v else { return "—" }
        let number = String(format: v >= 10 ? "%.0f" : "%.1f", v)
        return number + " " + L10n.t("unit.km")
    }

    static func uvLevel(_ v: Double?) -> (text: String, color: Color)? {
        guard let v else { return nil }
        switch Int(v.rounded()) {
        case ..<3:    return (L10n.t("weather.uv.low"), .green)
        case 3...5:   return (L10n.t("weather.uv.moderate"), .yellow)
        case 6...7:   return (L10n.t("weather.uv.high"), .orange)
        case 8...10:  return (L10n.t("weather.uv.veryHigh"), .red)
        default:      return (L10n.t("weather.uv.extreme"), .purple)
        }
    }

    static func compass(_ degrees: Double) -> String {
        let names = L10n.t("weather.compass").components(separatedBy: "|")
        let n = (degrees.truncatingRemainder(dividingBy: 360) + 360).truncatingRemainder(dividingBy: 360)
        let index = Int((n + 22.5) / 45) % 8
        return names.indices.contains(index) ? names[index] : ""
    }

    static func daylight(_ minutes: Int?) -> String {
        guard let m = minutes else { return "—" }
        return L10n.formatted("weather.daylight", m / 60, m % 60)
    }
}

private extension DayDetails {
 
    func focusHour(current: Date?) -> HourlyPoint? {
        if let current, let p = hours.first(where: { $0.hour == current }) { return p }
        return hours.indices.contains(12) ? hours[12] : hours.first
    }
}

// MARK: - Sheet

struct WeatherDetailsSheetView: View {
    let peakName: String
    let days: [DayDetails]
    let uvBoostPercent: Int

    private let currentHour: Date?
    private let todayIndex: Int?
    @State private var selectedDayIndex: Int
    @State private var selectedHour: Date?

    private let columns = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]

    init(peakName: String, days: [DayDetails], uvBoostPercent: Int = 0) {
        self.peakName = peakName
        self.days = days
        self.uvBoostPercent = uvBoostPercent

        
        let now = Date()
        let nearest = days.flatMap(\.hours).min {
            abs($0.hour.timeIntervalSince(now)) < abs($1.hour.timeIntervalSince(now))
        }
        let dayIdx = nearest.flatMap { n in
            days.firstIndex { $0.hours.contains { $0.hour == n.hour } }
        }
        self.currentHour = nearest?.hour
        self.todayIndex = dayIdx
        let start = dayIdx ?? 0
        _selectedDayIndex = State(initialValue: start)
        _selectedHour = State(initialValue:
            days.indices.contains(start) ? days[start].focusHour(current: nearest?.hour)?.hour : nil
        )
    }

    private var day: DayDetails? {
        days.indices.contains(selectedDayIndex) ? days[selectedDayIndex] : nil
    }

    private var selectedPoint: HourlyPoint? {
        day?.hours.first { $0.hour == selectedHour }
    }
    


    
    private var uvFootnote: String {
        var s = ""
        if uvBoostPercent > 0 {
            s += L10n.formatted("weather.uvFootnote.boosted", uvBoostPercent)
        } else {
            s += L10n.t("weather.uvFootnote.plain")
        }
        s += L10n.t("weather.uvFootnote.snow")
        return s
    }
    // ↑↑↑ конец вставки ↑↑↑

    

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(peakName)
                    .font(.title3.bold())
                    .foregroundColor(.white)

                dayChips

                if let day {
                    section(L10n.t("weather.tempByHour")) {
                        WeatherHourStrip(kind: .temp, day: day, currentHour: currentHour, selectedHour: $selectedHour)
                    }
                    section(L10n.t("weather.uvByHour")) {
                        WeatherHourStrip(kind: .uv, day: day, currentHour: currentHour, selectedHour: $selectedHour)
                        Text(uvFootnote)
                            .font(.caption2)
                            .foregroundColor(.white.opacity(0.55))
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    LazyVGrid(columns: columns, spacing: 10) {
                        cards(for: selectedPoint)
                    }

                    sunCard(for: day)
                }
            }
            .padding(16)
        }
        .presentationBackground(Color.black.opacity(0.9))
    }

    // MARK: Части

    private var dayChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Array(days.enumerated()), id: \.element.id) { idx, d in
                    Button(action: { select(idx) }) {
                        VStack(spacing: 1) {
                            Text(d.label).font(.caption.bold())
                            if idx == todayIndex {
                                Text(L10n.t("weather.today")).font(.system(size: 9))
                            }
                        }
                        .foregroundColor(idx == selectedDayIndex ? .black : .white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(idx == selectedDayIndex ? Color.white : Color.white.opacity(0.12), in: Capsule())
                    }
                }
            }
        }
    }

    private func select(_ idx: Int) {
        selectedDayIndex = idx
        selectedHour = days[idx].focusHour(current: currentHour)?.hour
    }

    @ViewBuilder
    private func section<C: View>(_ title: String, @ViewBuilder content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline.bold())
                .foregroundColor(.white)
            content()
        }
    }

    @ViewBuilder
    private func cards(for p: HourlyPoint?) -> some View {
        WeatherInfoCard(title: L10n.t("weather.condition")) {
            HStack(spacing: 8) {
                Image(systemName: WeatherCode.icon(p?.weatherCode))
                    .font(.title3)
                Text(WeatherCode.condition(p?.weatherCode))
                    .font(.subheadline.bold())
                    .fixedSize(horizontal: false, vertical: true)
            }
        }

        WeatherInfoCard(title: L10n.t("weather.feelsLike")) {
            Text(WX.deg(p?.feelsLike)).font(.title2.bold())
        }

        WeatherInfoCard(title: L10n.t("weather.humidity")) {
            Text(WX.val(p?.humidity, "%.0f", "%")).font(.title2.bold())
        }

        WeatherInfoCard(title: L10n.t("weather.wind")) {
            HStack(spacing: 8) {
                if let dir = p?.windDir {
                    Image(systemName: "arrow.up")
                        .font(.title3.bold())
                        .rotationEffect(.degrees(dir + 180))
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(WX.val(p?.windSpeed, "%.1f", " " + L10n.t("unit.ms"))).font(.headline)
                    Text(L10n.t("weather.gusts") + " " + WX.val(p?.windGust, "%.1f", " " + L10n.t("unit.ms")))
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.6))
                    if let dir = p?.windDir {
                        Text(WX.compass(dir)).font(.caption2.bold())
                    }
                }
            }
        }

        WeatherInfoCard(title: L10n.t("weather.visibility")) {
            Text(WX.visibility(p?.visibilityKm)).font(.title2.bold())
        }

        WeatherInfoCard(title: L10n.t("weather.uvIndex")) {
            let level = WX.uvLevel(p?.uv)
            HStack(spacing: 6) {
                Text(WX.val(p?.uv, "%.0f")).font(.title2.bold())
                if let level {
                    Text(level.text)
                        .font(.caption.bold())
                        .foregroundColor(level.color)
                }
            }
        }
    }

    private func sunCard(for d: DayDetails) -> some View {
        WeatherInfoCard(title: L10n.t("weather.sun")) {
            HStack(alignment: .top, spacing: 24) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("↑ " + L10n.t("weather.sunrise")).font(.caption2).foregroundColor(.white.opacity(0.6))
                    Text(d.sunrise ?? "—").font(.headline)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("↓ " + L10n.t("weather.sunset")).font(.caption2).foregroundColor(.white.opacity(0.6))
                    Text(d.sunset ?? "—").font(.headline)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(L10n.t("weather.daylightLabel")).font(.caption2).foregroundColor(.white.opacity(0.6))
                    Text(WX.daylight(d.daylightMinutes)).font(.headline)
                }
            }
        }
    }
}

// MARK: - Карточка

private struct WeatherInfoCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundColor(.white.opacity(0.6))
            content()
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - Полоса по часам (температура / УФ)

private struct WeatherHourStrip: View {
    enum Kind { case temp, uv }

    let kind: Kind
    let day: DayDetails
    let currentHour: Date?
    @Binding var selectedHour: Date?

    private let accent = Color(red: 0.2, green: 0.8, blue: 0.5)

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 8) {
                    ForEach(day.hours) { point in
                        cell(point)
                            .id(point.hour)
                            .onTapGesture { selectedHour = point.hour }
                    }
                }
            }
            .onAppear { scroll(proxy) }
            .onChange(of: day.id) { _, _ in scroll(proxy) }
        }
    }

    private func scroll(_ proxy: ScrollViewProxy) {
        guard let target = day.focusHour(current: currentHour)?.hour else { return }
        DispatchQueue.main.async {
            proxy.scrollTo(target, anchor: .center)
        }
    }

    @ViewBuilder
    private func cell(_ p: HourlyPoint) -> some View {
        let isCurrent = p.hour == currentHour
        let isSelected = p.hour == selectedHour

        VStack(spacing: 4) {
            Text(p.label)
                .font(.caption2)
                .foregroundColor(.white.opacity(0.7))

            switch kind {
            case .temp:
                Image(systemName: WeatherCode.icon(p.weatherCode))
                    .font(.system(size: 15))
                    .foregroundColor(.white)
                    .frame(height: 18)
                Text(WX.deg(p.temp))
                    .font(.subheadline.bold())
                    .foregroundColor(.white)
                Text(L10n.t("weather.feelsShort") + " " + WX.deg(p.feelsLike))
                    .font(.system(size: 9))
                    .foregroundColor(.white.opacity(0.55))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            case .uv:
                let level = WX.uvLevel(p.uv)
                Text(WX.val(p.uv, "%.0f"))
                    .font(.subheadline.bold())
                    .foregroundColor(.white)
                RoundedRectangle(cornerRadius: 2)
                    .fill(level?.color ?? Color.white.opacity(0.2))
                    .frame(width: 26, height: 4)
            }
        }
        .frame(width: 66)
        .padding(.vertical, 8)
        .background(isCurrent ? accent.opacity(0.28) : Color.white.opacity(0.08),
                    in: RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.white.opacity(isSelected ? 0.9 : 0), lineWidth: 1.5)
        )
    }
}
