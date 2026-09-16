
import Foundation
import UIKit
import Network
import UserNotifications
import Combine


struct PendingStoryShare: Codable {
    let imageFileName: String   // имя файла в Documents
    let createdAt: Date
    let isMultiPeak: Bool
}

@MainActor
final class StorySharingManager: NSObject, ObservableObject {
    static let shared = StorySharingManager()

    @Published var isNetworkAvailable: Bool = true
    @Published var pendingShare: PendingStoryShare?
    @Published var showReadyToShareBanner: Bool = false
    @Published var photoSaveState: PhotoSaveState = .idle

    enum PhotoSaveState: Equatable {
        case idle, saving, saved, failed
    }

    private let monitor = NWPathMonitor()
    private let monitorQueue = DispatchQueue(label: "StorySharingManager.NWPathMonitor")
    private let pendingShareKey = "pendingStoryShare"

    private override init() {
        super.init()
        loadPendingShare()
        startNetworkMonitoring()
    }

    // MARK: - Сохранение карточки (полностью офлайн)
    // MARK: - Сохранение карточки (полностью офлайн)
    @discardableResult
    func saveGeneratedStory(_ image: UIImage, isMultiPeak: Bool, alsoSaveToPhotos: Bool) -> Bool {
        guard let data = image.jpegData(compressionQuality: 0.95) else { return false }

        let fileName = "story_\(Int(Date().timeIntervalSince1970)).jpg"
        let url = documentsURL.appendingPathComponent(fileName)

        do {
            try data.write(to: url, options: .atomic)
        } catch {
            print("StorySharingManager: не удалось сохранить карточку — \(error)")
            return false
        }

        if alsoSaveToPhotos {
            photoSaveState = .saving
            let saver = PhotoLibrarySaver { [weak self] success in
                Task { @MainActor in
                    self?.photoSaveState = success ? .saved : .failed
                }
            }
            UIImageWriteToSavedPhotosAlbum(
                image, saver,
                #selector(PhotoLibrarySaver.image(_:didFinishSavingWithError:contextInfo:)),
                nil
            )
        }

        let pending = PendingStoryShare(imageFileName: fileName, createdAt: Date(), isMultiPeak: isMultiPeak)
        pendingShare = pending
        persistPendingShare(pending)

        if isNetworkAvailable {
            showReadyToShareBanner = true
        }

        return true
    }

    
    /// Текст плашки "Карточка сохранена! Мы напомним выложить её, когда вы спуститесь к сети"
    var offlineSavedMessage: String {
        L10n.t("story.savedOffline")
    }

    // MARK: - Мониторинг сети

    private func startNetworkMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            guard let self else { return }
            let available = path.status == .satisfied
            Task { @MainActor in
                let wasAvailable = self.isNetworkAvailable
                self.isNetworkAvailable = available

                // Переход offline -> online при наличии отложенной карточки
                if !wasAvailable, available, self.pendingShare != nil {
                    self.notifyStoryReadyToShare()
                }
            }
        }
        monitor.start(queue: monitorQueue)
    }

    private func notifyStoryReadyToShare() {
        showReadyToShareBanner = true
        scheduleLocalNotification()
    }

    // MARK: - Локальное push-уведомление

    private func scheduleLocalNotification() {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
            guard granted else { return }

            let content = UNMutableNotificationContent()
            content.title = L10n.t("story.pushTitle")   // например "Снова на связи!"
            content.body = L10n.t("story.pushBody")      // например "Карточка похода готова к публикации"
            content.sound = .default
            content.userInfo = ["action": "shareStory"]

            let request = UNNotificationRequest(
                identifier: "story-ready-to-share",
                content: content,
                trigger: UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
            )
            center.add(request)
        }
    }

    // MARK: - Шеринг в Instagram Stories

    /// Публикует сохранённую карточку через нативный интент Instagram Stories.
    /// ВАЖНО: требует добавить "instagram-stories" в LSApplicationQueriesSchemes в Info.plist
    /// (см. INTEGRATION.md).
    func shareToInstagramStories() {
        guard let pending = pendingShare else { return }
        let url = documentsURL.appendingPathComponent(pending.imageFileName)

        guard let imageData = try? Data(contentsOf: url),
              let storiesURL = URL(string: "instagram-stories://share") else { return }

        guard UIApplication.shared.canOpenURL(storiesURL) else {
            // Instagram не установлен — здесь можно показать алерт
            // или фолбэк на стандартный UIActivityViewController.
            print("StorySharingManager: Instagram не установлен на устройстве")
            return
        }

        let pasteboardItems: [String: Any] = [
            "com.instagram.sharedSticker.backgroundImage": imageData
        ]
        UIPasteboard.general.setItems(
            [pasteboardItems],
            options: [.expirationDate: Date().addingTimeInterval(60 * 5)]
        )

        UIApplication.shared.open(storiesURL, options: [:]) { [weak self] success in
            if success {
                Task { @MainActor in
                    self?.clearPendingShare()
                }
            }
        }
    }

    func dismissBanner() {
        showReadyToShareBanner = false
    }

    // MARK: - Персистентность

    private func persistPendingShare(_ pending: PendingStoryShare) {
        if let data = try? JSONEncoder().encode(pending) {
            UserDefaults.standard.set(data, forKey: pendingShareKey)
        }
    }

    private func loadPendingShare() {
        guard let data = UserDefaults.standard.data(forKey: pendingShareKey),
              let pending = try? JSONDecoder().decode(PendingStoryShare.self, from: data) else { return }
        pendingShare = pending
    }

    private func clearPendingShare() {
        pendingShare = nil
        UserDefaults.standard.removeObject(forKey: pendingShareKey)
        showReadyToShareBanner = false
    }

    private var documentsURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    
    private final class PhotoLibrarySaver: NSObject {
        private let completion: (Bool) -> Void
        init(completion: @escaping (Bool) -> Void) {
            self.completion = completion
        }
        @objc func image(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
            completion(error == nil)
        }
    }
}
