import Foundation
import CoreLocation

enum GPXLoader {

    private static var cache: [String: [CLLocationCoordinate2D]] = [:]
    static func loadCoordinates(fileName: String) -> [CLLocationCoordinate2D] {
        if let cached = cache[fileName] {
            return cached
        }

        guard let url = resolveURL(forFileName: fileName) else {
            print("⚠️ GPXLoader: файл \(fileName).gpx не найден в бандле")
            return []
        }

        guard let data = try? Data(contentsOf: url) else {
            print("⚠️ GPXLoader: не удалось прочитать \(fileName).gpx")
            return []
        }

        let delegate = TrackPointParser()
        let xmlParser = XMLParser(data: data)
        xmlParser.delegate = delegate
        xmlParser.parse()

        if let error = xmlParser.parserError {
            print("⚠️ GPXLoader: ошибка парсинга \(fileName).gpx — \(error.localizedDescription)")
        }

        cache[fileName] = delegate.coordinates
        return delegate.coordinates
    }

    private static func resolveURL(forFileName fileName: String) -> URL? {
        Bundle.main.url(forResource: fileName, withExtension: "gpx", subdirectory: "Trails")
            ?? Bundle.main.url(forResource: fileName, withExtension: "gpx")
    }
    static func clearCache() {
        cache.removeAll()
    }
}

private final class TrackPointParser: NSObject, XMLParserDelegate {
    private(set) var coordinates: [CLLocationCoordinate2D] = []

    func parser(
        _ parser: XMLParser,
        didStartElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?,
        attributes attributeDict: [String: String] = [:]
    ) {
        guard elementName == "trkpt" || elementName == "rtept" else { return }

        guard
            let latString = attributeDict["lat"], let lat = Double(latString),
            let lonString = attributeDict["lon"], let lon = Double(lonString)
        else { return }

        coordinates.append(CLLocationCoordinate2D(latitude: lat, longitude: lon))
    }
}
