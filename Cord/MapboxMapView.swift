import SwiftUI
import MapboxMaps

struct MapboxMapView: UIViewRepresentable {
    var peaks: [MountainPeak]
    var minZoomForMarkers: CGFloat = 10.0
    
    func makeUIView(context: Context) -> MapView {
        let mapView = MapView(frame: .zero)
        mapView.mapboxMap.loadStyleURI(.outdoors) { _ in
            context.coordinator.setupMarkers(on: mapView, peaks: peaks, minZoom: minZoomForMarkers)
        }
        context.coordinator.observeCamera(on: mapView, minZoom: minZoomForMarkers)
        return mapView
    }
    
    func updateUIView(_ uiView: MapView, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject {
        var parent: MapboxMapView
        var annotationManager: PointAnnotationManager?
        var cameraCancelable: Cancelable?
        
        init(_ parent: MapboxMapView) {
            self.parent = parent
        }
        
        func setupMarkers(on mapView: MapView, peaks: [MountainPeak], minZoom: CGFloat) {
            annotationManager = mapView.annotations.makePointAnnotationManager()
            var annotations = [PointAnnotation]()
            
            for peak in peaks {
                var annotation = PointAnnotation(coordinate: peak.coordinate)
                if let image = UIImage(named: "mountain_pin") {
                    annotation.image = .init(image: image, name: "mountain_pin")
                }
                annotation.textField = "\(peak.name)\n\(peak.elevation) м"
                annotation.textColor = .init(UIColor.black)
                annotation.textHaloColor = .init(UIColor.white)
                annotation.textHaloWidth = 1.0
                annotation.textAnchor = .top
                annotation.textOffset = [0, 1.2]
                annotations.append(annotation)
            }
            annotationManager?.annotations = annotations
            updateMarkerVisibility(zoom: mapView.mapboxMap.cameraState.zoom, minZoom: minZoom)
        }
        
        func observeCamera(on mapView: MapView, minZoom: CGFloat) {
            cameraCancelable = mapView.mapboxMap.onCameraChanged.observe { [weak self] _ in
                let currentZoom = mapView.mapboxMap.cameraState.zoom
                self?.updateMarkerVisibility(zoom: currentZoom, minZoom: minZoom)
            }
        }
        
        private func updateMarkerVisibility(zoom: CGFloat, minZoom: CGFloat) {
            let isVisible = zoom > minZoom
            annotationManager?.iconOpacity = isVisible ? 1.0 : 0.0
            annotationManager?.textOpacity = isVisible ? 1.0 : 0.0
        }
    }
}
