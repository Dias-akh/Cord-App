# Интеграция модуля Stories-шеринга

## 1. Новые файлы (просто добавить в таргет)

- `PeakStoryModels.swift` — `ConqueredPeak`, `HikeSession`, `PeakStoryDataStore`, `PeakElevationParser`
- `HikeTrackingManager.swift` — трекинг активного похода (дистанция/высота/время)
- `StoryRenderer.swift`
- `BrandingFooterView.swift`
- `SinglePeakStoryView.swift`
- `MultiPeakStoryView.swift`
- `StorySharingManager.swift`
- `PeakConfirmationFlow.swift`

⚠️ Тип для карточек называется **`ConqueredPeak`**, а не `Peak` — у тебя в
`MainMapView.swift` уже есть свой `struct Peak` (пины на карте, с `imageName`, без
`elevation`). Их специально развели, чтобы не было конфликта имён при компиляции.

Отредактировать нужно TODO-метки: `appName`, `shareLink` в `BrandingFooterView.swift`.

---

## 2. `Info.plist`

**Instagram-шеринг** — обязательно:

```xml
<key>LSApplicationQueriesSchemes</key>
<array>
    <string>instagram-stories</string>
</array>
<key>NSPhotoLibraryAddUsageDescription</key>
<string>Cord сохраняет карточку с вашим восхождением в галерею</string>
<key>NSCameraUsageDescription</key>
<string>Cord использует камеру, чтобы сделать фото на вершине для карточки</string>
```
<key>UIBackgroundModes</key>
<array><string>location</string></array>
**Трекинг похода (`HikeTrackingManager`)** — у тебя уже используется
`CLLocationManager` в `PeakConquestLocationManager`, значит `NSLocationWhenInUseUsageDescription`
уже есть. Дополнительно нужно только если хочешь, чтобы трек считался и при
свёрнутом приложении в фоне (рекомендую для похода — люди сворачивают приложение):

```xml
<key>UIBackgroundModes</key>
<array>
    <string>location</string>
</array>
```

Если этого ключа нет — `HikeTrackingManager` сам это определит и просто не будет
включать фоновое обновление (без крэша), но трек будет останавливаться при
сворачивании приложения.

---

## 3. Запуск трекинга — старт маршрута

В `MainMapView.swift` у тебя уже есть `sheet(isPresented: $isShowingSafetyConfirmation)`
с `TrailSafetyConfirmationView`, у которой `onConfirm` ставит `isTrailInProgress = true`:

```swift
// MainMapView.swift, внутри .sheet(isPresented: $isShowingSafetyConfirmation) { ... }
TrailSafetyConfirmationView(peak: peak, route: route, onConfirm: {
    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
        isTrailInProgress = true
    }
    HikeTrackingManager.shared.startTracking()   // <-- добавить эту строку
})
```

## 4. Остановка трекинга — отмена похода

Там же, в `activeNavigationView(for:)`, у кнопки с крестиком (сейчас она просто
скрывает панель):

```swift
Button(action: {
    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
        isTrailInProgress = false
    }
    HikeTrackingManager.shared.stopAndReset()   // <-- добавить эту строку
}) {
    Image(systemName: "xmark")
    // ...
}
```

---

## 5. Точка входа в карточку — момент подтверждения восхождения

Это `attemptConquerPeak(for:)` в `MainMapView.swift`. Сейчас он только вызывает
`viewModel.markPeakAsConquered` и показывает алерт с текстом. Нужно на успехе
дополнительно собрать `ConqueredPeak` и открыть `PeakConfirmationFlow`.

**5.1. Добавить `@State` в `MainMapView`** (рядом с остальными `@State` в начале файла):

```swift
@State private var confirmedPeakForStory: ConqueredPeak?
@State private var showPeakConfirmationFlow = false
```

**5.2. Заменить `attemptConquerPeak(for:)` на:**

```swift
private func attemptConquerPeak(for route: Trail) {
    let thresholdMeters = 70.0
    let matchedPeak = peaks.first { $0.name == route.targetPeakName }
    let destinationCoordinate = matchedPeak?.coordinate ?? route.endCoordinate
    let destinationLocation = CLLocation(
        latitude: destinationCoordinate.latitude,
        longitude: destinationCoordinate.longitude
    )

    conquestLocationManager.requestCurrentLocation { result in
        DispatchQueue.main.async {
            switch result {
            case .success(let currentLocation):
                let distance = currentLocation.distance(from: destinationLocation)

                if distance <= thresholdMeters {
                    viewModel.markPeakAsConquered(route.targetPeakName) { success, message in
                        guard success else {
                            conquestMessage = message
                            isShowingConquestAlert = true
                            return
                        }

                        
                                                   let elevation = PeakElevationParser.parse(from: route.targetPeakName) ?? 0
                            let tracker = HikeTrackingManager.shared
                            let confirmed = ConqueredPeak(
                                name: route.targetPeakName,
                                elevation: elevation,
                                latitude: destinationCoordinate.latitude,
                                longitude: destinationCoordinate.longitude,
                                reachedTimestamp: Date(),
                                sessionDistance: tracker.distanceMeters,
                                sessionElevationGain: Int(tracker.elevationGainMeters),
                                sessionDuration: tracker.duration
                            )
                        PeakStoryDataStore.shared.recordPeak(conqueredPeak)

                        confirmedPeakForStory = conqueredPeak
                        showPeakConfirmationFlow = true
                    }
                } else {
                    conquestMessage = L10n.formatted("map.notAtDestination", formatDistance(distance))
                    isShowingConquestAlert = true
                }

            case .failure(let error):
                conquestMessage = error.localizedDescription
                isShowingConquestAlert = true
            }
        }
    }
}
```

> Обрати внимание: сигнатура `viewModel.markPeakAsConquered(_:completion:)` в
> присланном коде вызывается как `{ _, message in ... }` — если первый параметр
> замыкания не Bool-флаг успеха, а что-то другое, поправь условие `guard success else`
> под свою реальную сигнатуру.

**5.3. Показать флоу** — добавить `.fullScreenCover` к корневому `ZStack` в
`MainMapView.body` (рядом с существующими `.sheet(...)`, `.alert(...)`):

```swift
// MainMapView.swift, рядом с .sheet(isPresented: $isShowingTimingsSheet, ...) { ... }
.fullScreenCover(isPresented: $showPeakConfirmationFlow) {
    if let peak = confirmedPeakForStory {
        PeakConfirmationFlow(confirmedPeak: peak) {
            showPeakConfirmationFlow = false
        }
    }
}
```

---

## 6. Глобальный баннер "карточка готова к публикации" (пункт 10 сценария)

Баннер должен быть виден на любом экране, а не только на карте, поэтому вешать
его нужно на корневой контейнер приложения (`RootTabView`/`ContentView` — не
показан в присланном коде), а не внутрь `MainMapView` или `ProfileView`:

```swift
struct RootTabView: View {
    var body: some View {
        TabView {
            MainMapView()
            ProfileView()
            // ...другие вкладки
        }
        .overlay(alignment: .top) {
            StoryReadyBanner()   // <-- добавить сюда
        }
    }
}
```

Если такого общего контейнера нет — добавь `.overlay(alignment: .top) { StoryReadyBanner() }`
к внешнему `ZStack` в `MainMapView.swift` (он там `ZStack(alignment: .bottom)` —
`overlay` можно навешивать поверх, alignment баннера всё равно `.top`).

---

## 7. Обработка тапа по push-уведомлению

В `AppDelegate` (или `@main App` через `UNUserNotificationCenterDelegate`, файл не
показан в присланном коде — добавь этот метод туда, где у тебя уже настроен
`UNUserNotificationCenter.current().delegate`):

```swift
func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
) {
    if response.notification.request.content.userInfo["action"] as? String == "shareStory" {
        Task { @MainActor in
            StorySharingManager.shared.shareToInstagramStories()
        }
    }
    completionHandler()
}
```

---

## 8. Локализация (`L10n`)

| Ключ | RU | EN |
|---|---|---|
| `peak.confirmedTitle` | Пик покорён! | Peak conquered! |
| `peak.takePhoto` | Сделать фото с вершины | Take a summit photo |
| `peak.defaultBackground` | Стандартный фон | Default background |
| `story.savedOffline` | Карточка сохранена! Мы напомним выложить её, когда вы спуститесь к сети | Card saved! We'll remind you to post it once you're back online |
| `story.shareToInstagram` | Поделиться в Instagram Stories | Share to Instagram Stories |
| `story.pushTitle` | Снова на связи! | Back online! |
| `story.pushBody` | Ваша карточка похода готова к публикации в Stories | Your hike card is ready to share to Stories |
| `story.bannerTitle` | Карточка готова | Card ready |
| `story.bannerSubtitle` | Нажмите, чтобы опубликовать в Stories | Tap to post to Stories |
| `common.close` | Закрыть | Close |

---

## 9. Как посмотреть дизайн карточек

**Вариант А — Xcode Preview (быстрее всего для итерации по дизайну).**
В `SinglePeakStoryView.swift` и `MultiPeakStoryView.swift` уже есть блоки `#Preview`
с тестовыми данными в самом низу файла. Просто:

1. Открой файл в Xcode.
2. `⌥⌘↩` (Option+Cmd+Return) — откроется канвас превью справа.
3. Если канвас не запустился сам — нажми "Resume" в углу канваса.

Холст карточки — 1080×1920pt (это Stories-формат), поэтому в превью он показан
уменьшенным в 3 раза (`.scaleEffect(0.33)`), иначе не влезет в канвас целиком.
Меняешь код `SinglePeakStoryView`/`MultiPeakStoryView` — превью обновляется
почти мгновенно, без полной сборки приложения. Это самый быстрый способ
подгонять отступы, шрифты, цвета.

Хочешь посмотреть с реальным фоновым фото вместо градиента — временно замени
`backgroundImage: nil` в блоке `#Preview` на `backgroundImage: UIImage(named: "любое_имя_из_ассетов")`.

**Вариант Б — реальный рендер в симуляторе (проверить итоговый PNG 1080×1920px).**
Xcode Preview показывает *View*, а не финальный битмап из `ImageRenderer` — если
хочешь убедиться, что `StoryRenderer.renderStoryImage` рендерит именно то, что
ты видишь (шрифты/blur иногда рендерятся чуть иначе в растре), нужно прогнать
реальный флоу:

1. Собери и запусти приложение на симуляторе/устройстве.
2. Дойди до `PeakConfirmationFlow` (либо через реальное покорение пика, либо
   временно вызови его вручную — например, повесь debug-кнопку где-нибудь,
   которая делает `confirmedPeakForStory = ConqueredPeak(...тестовые данные...); showPeakConfirmationFlow = true`).
3. После генерации откроется `StoryResultSheet` — там уже настоящий `UIImage`
   из `ImageRenderer`, отмасштабированный под экран через `.aspectRatio(9/16, contentMode: .fit)`.
4. Если сохранил в Галерею (`alsoSaveToPhotos: true` по умолчанию включено) —
   можешь открыть Photos в симуляторе и посмотреть картинку 1:1 в реальном
   разрешении 1080×1920px.

Для быстрой дизайн-итерации используй Вариант А, для финальной проверки перед
релизом — Вариант Б.

---

## 10. Что ещё стоит доработать под свой проект

- `PeakStoryDataStore` использует `UserDefaults` для простоты — если у тебя уже
  есть Core Data/SwiftData или Firestore-кэш восхождений (судя по
  `viewModel.currentUserData?["conqueredPeaks"]` в `ProfileView.swift`), можно
  либо оставить `PeakStoryDataStore` как отдельный локальный лог специально для
  карточек (не мешает основному хранилищу), либо переписать
  `recordPeak`/`peaksInLast24Hours` на чтение из твоего существующего кэша —
  принцип (фильтр по `reachedTimestamp` за последние 24ч) останется тем же.
- `HikeTrackingManager.elevationGainMeters` считает набор высоты по GPS-альтиметру
  телефона — точность в горах обычно ±10-20м. Если позже подключишь барометр
  (`CMAltimeter`), результат будет точнее — тогда замени способ подсчёта
  `elevationGainMeters` внутри `processNewLocation`.
- Если Instagram не установлен — сейчас просто лог в консоль в
  `shareToInstagramStories()`; добавь алерт или фолбэк на `UIActivityViewController`.
