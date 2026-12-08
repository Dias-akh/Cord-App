#if DEBUG
import Foundation
import CordRouting
import Synchronization
import os

/// Отладочная самопроверка маршрутизации (только DEBUG).
///
/// Запуск: аргумент `-CordRoutingSelfTest` (Xcode → Edit Scheme → Run → Arguments) или
/// `xcrun simctl launch booted <bundle id> -CordRoutingSelfTest`. Работает без входа в аккаунт.
/// Строит контрольные маршруты по встроенным тайлам через `RoutingService` и пишет в лог (категория
/// «Routing») время и сверку с CLI `cord-route` на Mac для той же сборки тайлов.
nonisolated enum RoutingSelfTest {
    static let launchArgument = "-CordRoutingSelfTest"

    /// Сборка тайлов, для которой записаны эталоны (`manifest.json` → `dataset_id`).
    private static let referenceDatasetID = "c41de9bac7e0c79b"

    private struct Case {
        let name: String
        let waypoints: [Coordinate]
        /// Эталон из `cord-route route --json` (длина, м) или ожидаемый код ошибки.
        let expectedLengthM: Double?
        let expectedError: String?
    }

    private static let medeu = Coordinate(lon: 77.058056, lat: 43.159722)
    private static let furmanov = Coordinate(lon: 77.116492, lat: 43.149454)
    private static let kimasar = Coordinate(lon: 77.087781, lat: 43.162479)
    private static let ayusai = Coordinate(lon: 76.944975, lat: 43.101481)
    private static let bao = Coordinate(lon: 76.980349, lat: 43.056534)

    private static let cases: [Case] = [
        Case(name: "Медео → Фурманова", waypoints: [medeu, furmanov], expectedLengthM: 6847.3, expectedError: nil),
        Case(name: "Медео → Кимасар → Фурманова", waypoints: [medeu, kimasar, furmanov], expectedLengthM: 6885.0, expectedError: nil),
        Case(name: "Аюсай → БАО", waypoints: [ayusai, bao], expectedLengthM: 7872.3, expectedError: nil),
        Case(name: "Медео → БАО", waypoints: [medeu, bao], expectedLengthM: 18708.5, expectedError: nil),
        Case(name: "Аюсай → Фурманова (4 тайла)", waypoints: [ayusai, furmanov], expectedLengthM: 29531.4, expectedError: nil),
        Case(name: "Капчагай (нет троп в 5 км)", waypoints: [Coordinate(lon: 77.40, lat: 43.85), medeu],
             expectedLengthM: nil, expectedError: "point_too_far"),
        Case(name: "Астана (вне данных)", waypoints: [Coordinate(lon: 71.43, lat: 51.13), medeu],
             expectedLengthM: nil, expectedError: "outside_coverage"),
    ]

    /// `-CordRoutingDownloadTest <URL manifest.json>`: скачать набор в Application Support, проверить
    /// исключение из бэкапа, маршрут по скачанному набору, повторную установку и удаление.
    /// Для проверки на Mac: `python3 -m http.server 8765 --bind 127.0.0.1 --directory <pipeline/build>` и
    /// `-CordRoutingDownloadTest http://127.0.0.1:8765/zailiysky_alatau/manifest.json`.
    static let downloadArgument = "-CordRoutingDownloadTest"

    static func runIfRequested() {
        // Аргумент принимается и без ведущего дефиса (`CordRoutingSelfTest`).
        let args = ProcessInfo.processInfo.arguments
        func matches(_ arg: String, _ name: String) -> Bool { arg == name || "-" + arg == name }
        if args.contains(where: { matches($0, launchArgument) }) {
            Task.detached(priority: .userInitiated) { await run() }
        }
        if args.contains(where: { matches($0, RoutePlannerSelfTest.argument) }) {
            Task { @MainActor in await RoutePlannerSelfTest.run() }
        }
        if let i = args.firstIndex(where: { matches($0, RoutePlannerSelfTest.previewArgument) }) {
            let state = i + 1 < args.count && !args[i + 1].hasPrefix("-") ? args[i + 1] : "route"
            Task { @MainActor in await RoutePlannerSelfTest.showPreview(state) }
        }
        if let i = args.firstIndex(where: { matches($0, downloadArgument) }), i + 1 < args.count,
           let url = URL(string: args[i + 1]) {
            Task.detached(priority: .userInitiated) { await runDownloadTest(manifestURL: url) }
        }
    }

    @concurrent
    static func run() async {
        let log = RoutingLog.logger
        let service = RoutingService.shared
        log.info("self-test: start")
        var failures = 0

        // Холодный проход (тайлы открываются впервые), затем тёплый (тайлы в кэше).
        for pass in ["cold", "warm"] {
            for c in cases {
                let verdict: String
                do {
                    let outcome = try await service.route(waypoints: c.waypoints)
                    let length = outcome.route.stats.lengthM
                    if let expected = c.expectedLengthM {
                        if outcome.dataset.datasetID != referenceDatasetID {
                            verdict = "OK (эталон для другой сборки тайлов, не сверяю)"
                        } else if abs(length - expected) < 0.5 {
                            verdict = "OK, совпадает с CLI"
                        } else {
                            verdict = "FAIL: длина \(length), CLI \(expected)"
                            failures += 1
                        }
                    } else {
                        verdict = "FAIL: ожидалась ошибка \(c.expectedError ?? "?")"
                        failures += 1
                    }
                    log.info("self-test [\(pass, privacy: .public)] \(c.name, privacy: .public): \(length / 1000, format: .fixed(precision: 2)) km, ↑\(outcome.route.stats.gainM, format: .fixed(precision: 0)) м, \(outcome.totalMs, format: .fixed(precision: 1)) ms — \(verdict, privacy: .public)")
                } catch {
                    let code = errorCode(error)
                    let ok = code == c.expectedError
                    if !ok { failures += 1 }
                    log.info("self-test [\(pass, privacy: .public)] \(c.name, privacy: .public): ошибка \(code, privacy: .public) — \(ok ? "OK" : "FAIL", privacy: .public)")
                }
            }
        }

        // Отмена: запрос, отменённый сразу после старта, должен завершиться CancellationError.
        let cancelled = Task.detached { try await service.route(waypoints: [ayusai, furmanov]) }
        cancelled.cancel()
        do {
            _ = try await cancelled.value
            log.info("self-test cancel: поиск успел завершиться до проверки отмены — OK (это допустимо)")
        } catch is CancellationError {
            log.info("self-test cancel: CancellationError — OK")
        } catch {
            failures += 1
            log.info("self-test cancel: FAIL, \(errorCode(error), privacy: .public)")
        }

        log.info("self-test: done, \(failures == 0 ? "ALL OK" : "\(failures) FAIL", privacy: .public)")
    }

    private final class ProgressProbe: Sendable {
        struct State { var calls = 0; var last = 0.0; var monotonic = true }
        let state = Mutex(State())
        func record(_ p: RegionDownloadProgress) {
            state.withLock { s in
                s.calls += 1
                if p.fraction < s.last { s.monotonic = false }
                s.last = p.fraction
            }
        }
    }

    @concurrent
    static func runDownloadTest(manifestURL: URL) async {
        let log = RoutingLog.logger
        let downloader = RegionDownloader()
        let service = RoutingService.shared
        var failures = 0
        func check(_ ok: Bool, _ what: String) {
            if !ok { failures += 1 }
            log.info("download-test: \(what, privacy: .public) — \(ok ? "OK" : "FAIL", privacy: .public)")
        }
        log.info("download-test: start \(manifestURL.absoluteString, privacy: .public)")

        // 1. Полная загрузка, даже если такая сборка уже встроена, и без копирования встроенных тайлов.
        let probe = ProgressProbe()
        do {
            let result = try await downloader.install(
                manifestURL: manifestURL, options: RegionInstallOptions(skipIfInstalled: false, reuseLocalTiles: false),
                progress: { probe.record($0) })
            guard case let .installed(dataset, bytes, reused, seconds) = result else {
                check(false, "ожидалась установка, получено alreadyInstalled")
                return
            }
            log.info("download-test: установлено в \(dataset.directory.path, privacy: .public): \(Double(bytes) / 1_048_576, format: .fixed(precision: 1)) MB за \(seconds, format: .fixed(precision: 2)) s, переиспользовано тайлов: \(reused)")
            let p = probe.state.withLock { $0 }
            check(p.calls > dataset.manifest.tiles.count && p.monotonic && p.last == 1,
                  "прогресс: \(p.calls) обновлений, монотонный, финал \(p.last)")
            check(RoutingStorage.isExcludedFromBackup(downloader.storage.root)
                  && RoutingStorage.isExcludedFromBackup(dataset.directory), "папки исключены из бэкапа")
            let files = (try? FileManager.default.contentsOfDirectory(atPath: dataset.directory.path)) ?? []
            check(files.filter { $0.hasSuffix(".crdg") }.count == dataset.manifest.tiles.count
                  && files.contains("manifest.json") && files.count == dataset.manifest.tiles.count + 1,
                  "в папке набора только тайлы и manifest (\(files.count) файлов)")
        } catch {
            check(false, "загрузка: \(error)")
            return
        }

        // 2. Маршрут строится по скачанному набору (при одинаковой дате сборки он предпочтительнее встроенного).
        do {
            let outcome = try await service.route(waypoints: [medeu, bao])
            check(outcome.dataset.source == .downloaded && abs(outcome.route.stats.lengthM - 18708.5) < 0.5,
                  "маршрут Медео → БАО по набору \(outcome.dataset.source.rawValue), \(Int(outcome.route.stats.lengthM)) м")
        } catch {
            check(false, "маршрут по скачанному набору: \(error)")
        }

        // 3. Та же сборка уже установлена — повторно не качаем.
        do {
            let again = try await downloader.install(manifestURL: manifestURL)
            if case .alreadyInstalled = again { check(true, "повторная установка пропущена") }
            else { check(false, "повторная установка не пропущена") }
        } catch {
            check(false, "повторная установка: \(error)")
        }

        // 4. Переустановка с переиспользованием локальных тайлов: из сети только manifest.
        do {
            let result = try await downloader.install(
                manifestURL: manifestURL, options: RegionInstallOptions(skipIfInstalled: false, reuseLocalTiles: true))
            if case let .installed(dataset, bytes, reused, _) = result {
                check(bytes == 0 && reused == dataset.manifest.tiles.count, "переустановка из локальных тайлов: скачано \(bytes) байт, переиспользовано \(reused)")
            } else {
                check(false, "переустановка не выполнена")
            }
        } catch {
            check(false, "переустановка: \(error)")
        }

        // 5. Удаление скачанного набора — маршрут снова по встроенному.
        do {
            for d in downloader.datasets.datasets() where d.source == .downloaded { try downloader.delete(d) }
            let outcome = try await service.route(waypoints: [medeu, bao])
            check(outcome.dataset.source == .bundled, "после удаления маршрут по набору \(outcome.dataset.source.rawValue)")
        } catch {
            check(false, "удаление: \(error)")
        }

        log.info("download-test: done, \(failures == 0 ? "ALL OK" : "\(failures) FAIL", privacy: .public)")
    }

    private static func errorCode(_ error: any Error) -> String {
        switch error {
        case RoutingFailure.engine(let e): e.code
        case RoutingFailure.outsideCoverage: "outside_coverage"
        case RoutingFailure.spansDatasets: "spans_datasets"
        case RoutingFailure.noOfflineData: "no_offline_data"
        case is CancellationError: "cancelled"
        default: String(describing: error)
        }
    }
}
#endif
