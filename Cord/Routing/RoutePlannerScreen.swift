import SwiftUI
import MapKit
import CordRouting

/// Вкладка «Маршруты»: карта с маршрутом и форма «Старт / точки / Финиш» снизу.
/// Подложка — MapKit (онлайн); сам маршрут строится офлайн по встроенным или скачанным тайлам.
struct RoutePlannerScreen: View {
    @StateObject private var planner: RoutePlanner
    @State private var camera: MapCameraPosition
    @State private var cameraDistance: Double = 40_000
    @State private var mapCenter = CLLocationCoordinate2D(latitude: 43.158974, longitude: 77.058559)
    @State private var searchTarget: SearchTarget?

    struct SearchTarget: Identifiable { let id: UUID }

    /// Подписи пиков видны при приближении.
    private static let peakNamesDistance: Double = 30_000

    init(planner: RoutePlanner? = nil, searchStopID: UUID? = nil) {
        _planner = StateObject(wrappedValue: planner ?? RoutePlanner())
        _searchTarget = State(initialValue: searchStopID.map(SearchTarget.init))
        _camera = State(initialValue: .region(MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 43.158974, longitude: 77.058559),
            span: MKCoordinateSpan(latitudeDelta: 0.3, longitudeDelta: 0.3))))
    }

    /// Места, выбранные в полях: их значки закрыты маркерами полей и не рисуются.
    private var chosenPlaceIDs: Set<String> {
        Set(planner.stops.compactMap(\.point?.place?.id))
    }

    /// Подписи пиков нужны, когда место выбирают; поверх готового маршрута они только мешают линии.
    private var showsPeakNames: Bool {
        cameraDistance < Self.peakNamesDistance && (planner.pickingStopID != nil || planner.outcome == nil)
    }

    var body: some View {
        MapReader { proxy in
            Map(position: $camera) {
                ForEach(RoutePlace.peaks.filter { !chosenPlaceIDs.contains($0.id) }) { place in
                    Annotation(place.name, coordinate: place.coordinate, anchor: .center) {
                        if case let .peak(imageName, _) = place.kind {
                            RoutePeakMarker(name: place.localizedName, imageName: imageName, showsName: showsPeakNames)
                        }
                    }
                    .annotationTitles(.hidden)
                }

                RoutePlacesMapContent(hiddenPlaceIDs: chosenPlaceIDs, cameraDistance: cameraDistance)

                RoutePlannerMapContent(stops: planner.stops,
                                       route: planner.outcome?.route,
                                       runs: planner.runs,
                                       isRouting: planner.isRouting,
                                       highlightedStopID: planner.pickingStopID)

                UserAnnotation()
            }
            .mapStyle(.hybrid(elevation: .realistic, pointsOfInterest: .excludingAll))
            .mapControls {
                MapUserLocationButton()
                MapCompass()
                MapScaleView()
            }
            .onMapCameraChange(frequency: .continuous) { context in
                planner.mapCameraDidChange(distance: context.camera.distance)
                if abs(context.camera.distance - cameraDistance) > 1000 { cameraDistance = context.camera.distance }
            }
            .onMapCameraChange(frequency: .onEnd) { context in
                mapCenter = context.camera.centerCoordinate
            }
            .gesture(
                SpatialTapGesture().onEnded { value in
                    planner.handleMapTap(at: value.location, proxy: proxy, places: RoutePlace.all)
                },
                including: planner.pickingStopID != nil ? .all : .subviews
            )
        }
        .overlay(alignment: .topLeading) {
            if planner.pickingStopID == nil {
                MapCenterWeatherControl(center: mapCenter)
                    .padding(.leading, 12)
                    .padding(.top, 8)
                    .transition(.opacity)
            }
        }
        .safeAreaInset(edge: .top) {
            if let id = planner.pickingStopID {
                RoutePickBanner(title: L10n.formatted("routing.pick.title", RoutePlannerText.roleTitle(planner.role(of: id)))) {
                    planner.cancelPicking()
                }
                .padding(.horizontal)
                .padding(.top, 8)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .safeAreaInset(edge: .bottom) {
            if planner.pickingStopID == nil {
                RoutePlannerForm(planner: planner) { searchTarget = SearchTarget(id: $0) }
                    .padding(.horizontal, 12)
                    .padding(.bottom, 8)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.25), value: planner.pickingStopID)
        .sheet(item: $searchTarget) { target in
            RouteStopSearchSheet(planner: planner, stopID: target.id, places: RoutePlace.all) { picked in
                if picked { fitStops() }
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
        .onAppear { planner.prepare() }
        .onChange(of: planner.routeVersion) { _, _ in fitRoute() }
    }

    // MARK: - Камера

    private func fitRoute() {
        guard let route = planner.outcome?.route else { return }
        fit(route.coordinates.map(\.clCoordinate) + planner.stops.compactMap(\.point?.coordinate))
    }

    private func fitStops() {
        let points = planner.stops.compactMap(\.point?.coordinate)
        guard !points.isEmpty else { return }
        fit(points)
    }

    private func fit(_ coordinates: [CLLocationCoordinate2D]) {
        guard let first = coordinates.first else { return }
        var rect = MKMapRect(origin: MKMapPoint(first), size: MKMapSize(width: 0, height: 0))
        for c in coordinates.dropFirst() {
            rect = rect.union(MKMapRect(origin: MKMapPoint(c), size: MKMapSize(width: 0, height: 0)))
        }
        // Минимальный размер — примерно 1,5 км, чтобы одна точка не приближалась до домов.
        let minSide = 1500 * MKMapPointsPerMeterAtLatitude(first.latitude)
        let side = max(rect.width, rect.height, minSide)
        rect = rect.insetBy(dx: -(side - rect.width) / 2 - side * 0.15, dy: -(side - rect.height) / 2 - side * 0.15)
        withAnimation(.easeInOut(duration: 0.6)) { camera = .rect(rect) }
    }
}

/// Плашка сверху в режиме выбора места на карте.
struct RoutePickBanner: View {
    let title: String
    let onCancel: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "hand.tap")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(CordPalette.mint)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.bold())
                    .foregroundStyle(CordPalette.milk)
                Text(L10n.t("routing.pick.hint"))
                    .font(.caption)
                    .foregroundStyle(CordPalette.gray)
            }
            Spacer(minLength: 8)
            Button(L10n.t("common.cancel"), action: onCancel)
                .font(.subheadline.bold())
                .foregroundStyle(CordPalette.mint)
        }
        .padding(14)
        .background(CordPalette.graphiteRaised.opacity(0.95), in: RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 4)
    }
}
