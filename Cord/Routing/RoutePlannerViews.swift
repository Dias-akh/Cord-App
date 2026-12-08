import SwiftUI
import CoreLocation
import CordRouting

// MARK: - Форматирование

enum RoutingFormat {
    private static var locale: Locale { Locale(identifier: AppLanguage.current.rawValue) }

    /// «6,8 км» / «6.8 km»; до 10 км — с десятыми.
    static func distance(_ meters: Double) -> String {
        let km = meters / 1000
        let digits = km < 10 ? 1 : 0
        let number = km.formatted(.number.precision(.fractionLength(digits)).locale(locale))
        return L10n.formatted("routing.unit.km", number)
    }

    /// «1 240 м» / «1,240 m».
    static func meters(_ meters: Double) -> String {
        let number = Int(meters.rounded()).formatted(.number.locale(locale))
        return L10n.formatted("routing.unit.m", number)
    }

    static func coordinate(_ c: CLLocationCoordinate2D) -> String {
        String(format: "%.5f, %.5f", c.latitude, c.longitude)
    }
}

// MARK: - Форма маршрута

/// Форма снизу: «Старт», «+ Добавить точку», «Финиш», затем сводка и раскраска линии.
struct RoutePlannerForm: View {
    @ObservedObject var planner: RoutePlanner
    let onSearch: (UUID) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Text(L10n.t("routing.title"))
                    .font(.headline)
                    .foregroundStyle(CordPalette.milk)
                Spacer()
                headerButton("arrow.up.arrow.down", L10n.t("routing.action.swap"),
                             enabled: planner.stops.contains { $0.point != nil }) { planner.swapDirection() }
                headerButton("arrow.counterclockwise", L10n.t("routing.action.reset"), enabled: true) { planner.reset() }
            }

            VStack(alignment: .leading, spacing: 6) {
                ForEach(Array(planner.stops.enumerated()), id: \.element.id) { index, stop in
                    if index == planner.stops.count - 1 && planner.canAddVia {
                        addPointButton
                    }
                    RouteStopRow(planner: planner, stop: stop,
                                 role: WaypointRole(index: index, count: planner.stops.count),
                                 onSearch: { onSearch(stop.id) })
                }
            }

            Divider().overlay(Color.white.opacity(0.08))

            status

            if !planner.runs.isEmpty {
                colorModeRow
                RoutingFlowLayout(spacing: 12, lineSpacing: 6) {
                    ForEach(Set(planner.runs.map(\.colorClass)).sorted()) { cls in
                        HStack(spacing: 5) {
                            Capsule().fill(cls.color).frame(width: 14, height: 5)
                            Text(L10n.t(cls.legendKey))
                                .font(.caption)
                                .foregroundStyle(CordPalette.gray)
                        }
                    }
                }
            }
        }
        .padding(14)
        .background(CordPalette.graphiteRaised.opacity(0.97), in: RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.35), radius: 8, x: 0, y: 4)
    }

    /// Небольшая кнопка между полями — добавляет промежуточную точку перед финишем.
    private var addPointButton: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) { _ = planner.addVia() }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "plus.circle.fill")
                Text(L10n.t("routing.action.addPoint"))
            }
            .font(.caption.bold())
            .foregroundStyle(CordPalette.mint)
            .padding(.vertical, 2)
        }
        .padding(.leading, 40)
    }

    @ViewBuilder
    private var status: some View {
        if planner.isRouting && planner.outcome == nil {
            HStack(spacing: 8) {
                ProgressView().tint(CordPalette.mint)
                Text(L10n.t("routing.status.routing"))
                    .font(.subheadline)
                    .foregroundStyle(CordPalette.milk)
            }
        } else if let message = planner.errorMessage {
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(CordPalette.orange)
                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(CordPalette.milk)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } else if let outcome = planner.outcome {
            HStack(spacing: 14) {
                Label(RoutingFormat.distance(outcome.route.stats.lengthM), systemImage: "point.topleft.down.to.point.bottomright.curvepath")
                Label(RoutingFormat.meters(outcome.route.stats.gainM), systemImage: "arrow.up.right")
                Label(RoutingFormat.meters(outcome.route.stats.lossM), systemImage: "arrow.down.right")
                Spacer(minLength: 0)
                if planner.isRouting {
                    ProgressView().tint(CordPalette.mint)
                }
                #if DEBUG
                Text("\(Int(outcome.totalMs.rounded())) ms")
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(CordPalette.gray)
                #endif
            }
            .font(.subheadline.bold())
            .foregroundStyle(CordPalette.milk)
            .labelStyle(CompactLabelStyle())
        } else {
            Text(L10n.t(planner.stops[0].point == nil ? "routing.status.chooseStart" : "routing.status.chooseFinish"))
                .font(.subheadline)
                .foregroundStyle(CordPalette.gray)
        }
    }

    private var colorModeRow: some View {
        HStack(spacing: 6) {
            ForEach(RouteColorMode.allCases) { mode in
                let isOn = planner.colorMode == mode
                Button {
                    planner.colorMode = mode
                } label: {
                    Text(L10n.t(mode.titleKey))
                        .font(.footnote.bold())
                        .foregroundStyle(isOn ? CordPalette.graphite : CordPalette.milk)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(isOn ? CordPalette.mint : Color.white.opacity(0.08), in: Capsule())
                }
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
            Spacer(minLength: 0)
        }
    }

    private func headerButton(_ icon: String, _ title: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(enabled ? CordPalette.milk : CordPalette.gray.opacity(0.5))
                .frame(width: 34, height: 34)
                .background(Color.white.opacity(0.08), in: Circle())
        }
        .disabled(!enabled)
        .accessibilityLabel(title)
    }
}

/// Строка поля: маркер, поле (касание — поиск), кнопка «указать на карте», для промежуточной — «убрать».
struct RouteStopRow: View {
    @ObservedObject var planner: RoutePlanner
    let stop: RouteStop
    let role: WaypointRole
    let onSearch: () -> Void

    private var isVia: Bool { if case .via = role { true } else { false } }

    var body: some View {
        HStack(spacing: 8) {
            RouteWaypointMarker(role: role, isHighlighted: false)
                .frame(width: 32)

            Button(action: onSearch) {
                HStack(spacing: 8) {
                    fieldContent
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .frame(minHeight: 44)
                .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 12))
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Button { planner.beginPicking(stop.id) } label: {
                Image(systemName: "map")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(CordPalette.mint)
                    .frame(width: 44, height: 44)
                    .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 12))
            }
            .accessibilityLabel(L10n.t("routing.action.pickOnMap"))

            if isVia {
                Button { withAnimation(.easeInOut(duration: 0.2)) { planner.remove(stop.id) } } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(CordPalette.gray)
                        .frame(width: 28, height: 44)
                }
                .accessibilityLabel(L10n.t("routing.action.removePoint"))
            }
        }
    }

    @ViewBuilder
    private var fieldContent: some View {
        if planner.locatingStopID == stop.id {
            ProgressView().tint(CordPalette.mint).controlSize(.small)
            Text(L10n.t("routing.locating"))
                .font(.subheadline)
                .foregroundStyle(CordPalette.gray)
        } else if let point = stop.point {
            VStack(alignment: .leading, spacing: 1) {
                Text(RoutePlannerText.placeTitle(point) ?? L10n.t("routing.mapPoint"))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(CordPalette.milk)
                    .lineLimit(1)
                if point.place == nil && !point.isMyLocation {
                    Text(RoutingFormat.coordinate(point.coordinate))
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(CordPalette.gray)
                }
            }
        } else {
            VStack(alignment: .leading, spacing: 1) {
                Text(L10n.t(placeholderKey))
                    .font(.subheadline)
                    .foregroundStyle(CordPalette.gray)
                if planner.locationFailedStopID == stop.id {
                    Text(L10n.t("routing.location.unavailable"))
                        .font(.caption2)
                        .foregroundStyle(CordPalette.orange)
                }
            }
        }
    }

    private var placeholderKey: String {
        switch role {
        case .start: "routing.placeholder.start"
        case .via: "routing.placeholder.via"
        case .finish: "routing.placeholder.finish"
        }
    }
}

private struct CompactLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 4) {
            configuration.icon
                .font(.caption.bold())
                .foregroundStyle(CordPalette.mint)
            configuration.title
        }
    }
}

// MARK: - Поиск места

/// Выбор места для поля: моё местоположение, точка на карте, места (Медеу, канатка) и пики —
/// по близости к старту либо по алфавиту.
struct RouteStopSearchSheet: View {
    @ObservedObject var planner: RoutePlanner
    let stopID: UUID
    let places: [RoutePlace]
    /// Вызывается после выбора; `true` — выбрано конкретное место, карту стоит к нему подвести.
    let onFinish: (Bool) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    private var origin: CLLocation? {
        guard stopID != planner.startID, let c = planner.stops.first?.point?.coordinate else { return nil }
        return CLLocation(latitude: c.latitude, longitude: c.longitude)
    }

    private func results(peaks: Bool) -> [(place: RoutePlace, distance: Double?)] {
        let q = query.trimmingCharacters(in: .whitespaces)
        let origin = origin
        let items = places
            .filter { $0.isPeak == peaks }
            .filter { q.isEmpty || $0.localizedName.localizedCaseInsensitiveContains(q) || $0.name.localizedCaseInsensitiveContains(q) }
            .map { place in
                (place: place, distance: origin?.distance(from: CLLocation(latitude: place.coordinate.latitude,
                                                                          longitude: place.coordinate.longitude)))
            }
        if origin != nil { return items.sorted { ($0.distance ?? 0) < ($1.distance ?? 0) } }
        return items.sorted { $0.place.localizedName.localizedStandardCompare($1.place.localizedName) == .orderedAscending }
    }

    var body: some View {
        let spots = results(peaks: false)
        let peaks = results(peaks: true)
        NavigationStack {
            List {
                if query.isEmpty {
                    Section {
                        Button {
                            planner.useMyLocation(for: stopID)
                            dismiss()
                            onFinish(false)
                        } label: {
                            Label(L10n.t("routing.myLocation"), systemImage: "location.fill")
                        }
                        Button {
                            planner.beginPicking(stopID)
                            dismiss()
                            onFinish(false)
                        } label: {
                            Label(L10n.t("routing.action.pickOnMap"), systemImage: "map")
                        }
                    }
                    .listRowBackground(CordPalette.graphiteRaised)
                    .foregroundStyle(CordPalette.milk)
                }
                if !spots.isEmpty {
                    section(L10n.t("routing.search.places"), spots)
                }
                if !peaks.isEmpty {
                    section(L10n.t(origin == nil ? "routing.search.peaks" : "routing.search.peaksNearby"), peaks)
                }
            }
            .overlay {
                if spots.isEmpty && peaks.isEmpty {
                    Text(L10n.t("routing.search.empty"))
                        .font(.subheadline)
                        .foregroundStyle(CordPalette.gray)
                }
            }
            .scrollContentBackground(.hidden)
            .background(CordPalette.graphite)
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always),
                        prompt: Text(L10n.t("routing.search.prompt")))
            .navigationTitle(RoutePlannerText.roleTitle(planner.role(of: stopID)))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.t("common.cancel")) { dismiss() }
                }
            }
        }
        .tint(CordPalette.mint)
        .preferredColorScheme(.dark)
    }

    private func section(_ title: String, _ items: [(place: RoutePlace, distance: Double?)]) -> some View {
        Section {
            ForEach(items, id: \.place.id) { item in
                Button {
                    planner.set(stopID, to: PlannerWaypoint(place: item.place))
                    dismiss()
                    onFinish(true)
                } label: {
                    HStack(spacing: 12) {
                        icon(for: item.place)
                        Text(item.place.localizedName)
                            .foregroundStyle(CordPalette.milk)
                        Spacer(minLength: 8)
                        if let distance = item.distance {
                            Text(RoutingFormat.distance(distance))
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(CordPalette.gray)
                        }
                    }
                }
            }
            .listRowBackground(CordPalette.graphiteRaised)
        } header: {
            Text(title)
        }
    }

    @ViewBuilder
    private func icon(for place: RoutePlace) -> some View {
        switch place.kind {
        case let .peak(imageName, _):
            CordPeakIcon(imageName: imageName, size: 24)
        case let .landmark(kind):
            Image(systemName: kind.systemImage)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(CordPalette.graphite)
                .frame(width: 24, height: 24)
                .background(CordPalette.mint, in: Circle())
        case .cableCarStation:
            Image(systemName: "tram.fill")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(CordPalette.graphite)
                .frame(width: 24, height: 24)
                .background(CordPalette.milk, in: Circle())
        }
    }
}

// MARK: - Раскладка с переносом

/// Строки элементов с переносом: следующий элемент уходит на новую строку, если не помещается.
struct RoutingFlowLayout: Layout {
    var spacing: CGFloat = 8
    var lineSpacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = arrange(width: proposal.width ?? .infinity, subviews: subviews)
        let width = rows.map { $0.width }.max() ?? 0
        let height = rows.reduce(0) { $0 + $1.height } + lineSpacing * CGFloat(max(rows.count - 1, 0))
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for row in arrange(width: bounds.width, subviews: subviews) {
            var x = bounds.minX
            for index in row.indices {
                let size = subviews[index].sizeThatFits(.unspecified)
                subviews[index].place(at: CGPoint(x: x, y: y + (row.height - size.height) / 2), proposal: ProposedViewSize(size))
                x += size.width + spacing
            }
            y += row.height + lineSpacing
        }
    }

    private struct Row { var indices: [Int] = []; var width: CGFloat = 0; var height: CGFloat = 0 }

    private func arrange(width: CGFloat, subviews: Subviews) -> [Row] {
        var rows: [Row] = []
        var row = Row()
        for index in subviews.indices {
            let size = subviews[index].sizeThatFits(.unspecified)
            let needed = row.indices.isEmpty ? size.width : row.width + spacing + size.width
            if !row.indices.isEmpty && needed > width {
                rows.append(row)
                row = Row()
            }
            row.width = row.indices.isEmpty ? size.width : row.width + spacing + size.width
            row.height = max(row.height, size.height)
            row.indices.append(index)
        }
        if !row.indices.isEmpty { rows.append(row) }
        return rows
    }
}
