import Foundation
import CoreLocation

// ЗАГРУЗЧИК GPX-ТРЕКОВ
//
// Читает координаты маршрута из .gpx файла (папка "Trails" в проекте,
// добавленная в таргет как folder reference — синяя папка в Xcode).
// Результат парсинга кешируется в памяти, так что повторный показ
// одного и того же маршрута не перечитывает файл с диска.
//
// Понимает точки как <trkpt lat="..." lon="..."/>, так и <rtept ...>,
// т.к. разные сервисы экспорта GPX используют то один, то другой тег.
enum GPXLoader {

    private static var cache: [String: [CLLocationCoordinate2D]] = [:]

    /// Возвращает координаты трека по имени GPX-файла (без расширения .gpx).
    /// Если файл не найден или не парсится — возвращает пустой массив
    /// (Trail.lineCoordinates в этом случае сам подставит запасной вариант).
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

    /// Ищет .gpx сначала в подпапке "Trails", потом просто в корне бандла —
    /// это позволяет не привязываться к тому, как именно папка добавлена в таргет.
    private static func resolveURL(forFileName fileName: String) -> URL? {
        Bundle.main.url(forResource: fileName, withExtension: "gpx", subdirectory: "Trails")
            ?? Bundle.main.url(forResource: fileName, withExtension: "gpx")
    }

    /// На случай смены языка/данных в рантайме — сбрасывает кеш.
    static func clearCache() {
        cache.removeAll()
    }
}

// Простой SAX-парсер, вытаскивающий из GPX только точки трека/маршрута.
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
