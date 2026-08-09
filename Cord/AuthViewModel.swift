import Foundation
import FirebaseAuth
import Combine
import FirebaseFirestore
import Network
import UserNotifications

// Состояния авторизации приложения для предотвращения мерцания экрана
enum AuthState {
    case checking        // Приложение только запустилось и проверяет сессию
    case authenticated   // Пользователь успешно вошел
    case unauthenticated // Пользователь не вошел (показываем вход/регистрацию)
}

// Модель для отображения друга в списке UI
struct FriendModel: Identifiable, Hashable {
    let id: String         // UID из Firebase (Document ID)
    let username: String   // Юзернейм
    let isOnline: Bool     // Статус присутствия
}

struct PendingConqueredPeak: Codable, Equatable {
    let uid: String
    let peakName: String
    let createdAt: Date
}

class AuthViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var username = ""
    
    @Published var errorMessage = ""
    
    // ДОБАВЛЕНО: Массив для хранения товаров/услуг из БД
    @Published var marketplaceItems: [MarketplaceItem] = []
    
    // Переключаем логику на новое состояние (по умолчанию — проверка)
    @Published var authState: AuthState = .checking
    
    // Хранилище для живых данных текущего пользователя из Firestore
    @Published var currentUserData: [String: Any]? = nil
    
    // Массив для хранения входящих запросов в друзья
    @Published var incomingRequests: [[String: Any]] = []
    
    // Готовый список друзей с детальной информацией (username, онлайн-статус)
    @Published var friendsList: [FriendModel] = []
    
    // 1. Возвращает реальное количество покоренных вершин для вывода в карточке
    var conqueredPeaksCount: Int {
        let peaks = currentUserData?["conqueredPeaks"] as? [String] ?? []
        return peaks.count
    }
    
    var conqueredPeakNames: [String] {
        currentUserData?["conqueredPeaks"] as? [String] ?? []
    }
    var favoritePeakNames: [String] {
        currentUserData?["favoritePeaks"] as? [String] ?? []
    }
    // ДОБАВЛЕНО: Возвращает количество оставленных/полученных отзывов
    var reviewsCount: Int {
        let reviews = currentUserData?["reviews"] as? [String] ?? []
        return reviews.count
    }
        
    // ДОБАВЛЕНО: Возвращает количество открытых достижений
    var achievementsCount: Int {
        let achievements = currentUserData?["achievements"] as? [String] ?? []
        return achievements.count
    }
        
    // ДОБАВЛЕНО: Возвращает количество друзей (длина массива, который чистится от фантомов)
    var friendsCount: Int {
        let friends = currentUserData?["friends"] as? [String] ?? []
        return friends.count
    }
        
    // 2. Генерирует массив точек для графика на основе количества вершин.
    var peakStatisticsData: [Double] {
        let total = Double(conqueredPeaksCount)
        guard total > 0 else { return [0, 0, 0, 0] }
        return [total * 0.2, total * 0.4, total * 0.7, total]
    }
    
    var isFullyRegistered: Bool {
        get { authState == .authenticated }
        set { authState = newValue ? .authenticated : .unauthenticated }
    }
    
    private let db = Firestore.firestore()
    private var authListenerHandle: AuthStateDidChangeListenerHandle?
    private var currentUserListener: ListenerRegistration?
    private var requestsListener: ListenerRegistration?
    private var friendsListener: ListenerRegistration?
    private let networkMonitor = NWPathMonitor()
    private let networkQueue = DispatchQueue(label: "ConqueredPeaksNetworkMonitor")
    private var isOnline = true
    
    // ДОБАВЛЕНО: Управление слушателем маркетплейса
    private var marketplaceListener: ListenerRegistration?
    
    // Внутренний кэш для отслеживания изменений в списке друзей
    private var lastObservedFriendsList: [String] = []
    
    private var pendingConqueredPeaksURL: URL {
        let directory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return directory.appendingPathComponent("pending_conquered_peaks.json")
    }
    
    // MARK: - Инициализатор
    init() {
        setupNetworkMonitor()
        
        self.authListenerHandle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            guard let self = self else { return }
            
            if let user = user {
                self.listenToCurrentUserProfile(uid: user.uid)
                self.fetchMarketplaceItems() // ДОБАВЛЕНО: Загружаем маркетплейс при входе
                self.flushPendingConqueredPeaks()
            } else {
                DispatchQueue.main.async {
                    self.cleanAllListeners()
                    self.currentUserData = nil
                    self.friendsList = []
                    self.marketplaceItems = [] // ДОБАВЛЕНО: Очищаем маркетплейс при выходе
                    self.lastObservedFriendsList = []
                    self.authState = .unauthenticated
                }
            }
        }
    }
    
    deinit {
        if let handle = authListenerHandle {
            Auth.auth().removeStateDidChangeListener(handle)
        }
        cleanAllListeners()
        networkMonitor.cancel()
    }
    
    private func cleanAllListeners() {
        currentUserListener?.remove()
        requestsListener?.remove()
        friendsListener?.remove()
        marketplaceListener?.remove() // ДОБАВЛЕНО: Останавливаем прослушивание
    }
    
    private func setupNetworkMonitor() {
        networkMonitor.pathUpdateHandler = { [weak self] path in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                self.isOnline = path.status == .satisfied
                
                if self.isOnline {
                    self.flushPendingConqueredPeaks()
                }
            }
        }
        networkMonitor.start(queue: networkQueue)
    }
    
    private func loadPendingConqueredPeaks() -> [PendingConqueredPeak] {
        guard let data = try? Data(contentsOf: pendingConqueredPeaksURL),
              let peaks = try? JSONDecoder().decode([PendingConqueredPeak].self, from: data) else {
            return []
        }
        
        return peaks
    }
    
    private func savePendingConqueredPeaks(_ peaks: [PendingConqueredPeak]) {
        guard let data = try? JSONEncoder().encode(peaks) else { return }
        try? data.write(to: pendingConqueredPeaksURL, options: .atomic)
    }
    
    private func enqueuePendingConqueredPeak(uid: String, peakName: String) {
        var pendingPeaks = loadPendingConqueredPeaks()
        
        guard !pendingPeaks.contains(where: { $0.uid == uid && $0.peakName == peakName }) else {
            return
        }
        
        pendingPeaks.append(PendingConqueredPeak(uid: uid, peakName: peakName, createdAt: Date()))
        savePendingConqueredPeaks(pendingPeaks)
    }
    
    private func schedulePendingPeakReminder(peakName: String) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            guard granted else { return }
            
            let content = UNMutableNotificationContent()
            content.title = L10n.t("map.peakSavedOffline")
            content.body = "\(L10n.place(peakName))"
            content.sound = .default
            
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 10, repeats: false)
            let request = UNNotificationRequest(
                identifier: "pending-conquered-peak-\(peakName)",
                content: content,
                trigger: trigger
            )
            
            UNUserNotificationCenter.current().add(request)
        }
    }
    
    private func removePendingConqueredPeak(_ peak: PendingConqueredPeak) {
        let filteredPeaks = loadPendingConqueredPeaks().filter { $0 != peak }
        savePendingConqueredPeaks(filteredPeaks)
    }
    
    private func hasPendingConqueredPeak(uid: String, peakName: String) -> Bool {
        loadPendingConqueredPeaks().contains { $0.uid == uid && $0.peakName == peakName }
    }
    
    private func addConqueredPeakLocally(_ peakName: String) {
        var data = currentUserData ?? [:]
        var peaks = data["conqueredPeaks"] as? [String] ?? []
        
        if !peaks.contains(peakName) {
            peaks.append(peakName)
            data["conqueredPeaks"] = peaks
        }
        var favorites = data["favoritePeaks"] as? [String] ?? []
        if favorites.contains(peakName) {
            favorites.removeAll { $0 == peakName }
            data["favoritePeaks"] = favorites
        }
        
        currentUserData = data
    }
    
    private func pendingPeakNames(for uid: String) -> [String] {
        loadPendingConqueredPeaks()
            .filter { $0.uid == uid }
            .map { $0.peakName }
    }
    
    private func dataMergingPendingPeaks(_ data: [String: Any], uid: String) -> [String: Any] {
        var mergedData = data
        var peaks = mergedData["conqueredPeaks"] as? [String] ?? []
        
        for peakName in pendingPeakNames(for: uid) where !peaks.contains(peakName) {
            peaks.append(peakName)
        }
        
        mergedData["conqueredPeaks"] = peaks
        return mergedData
    }
    
    private func flushPendingConqueredPeaks() {
        guard isOnline, let currentUID = Auth.auth().currentUser?.uid else { return }
        
        let pendingPeaks = loadPendingConqueredPeaks().filter { $0.uid == currentUID }
        guard !pendingPeaks.isEmpty else { return }
        
        for peak in pendingPeaks {
            db.collection("users").document(peak.uid).updateData([
                "conqueredPeaks": FieldValue.arrayUnion([peak.peakName]),
                "favoritePeaks": FieldValue.arrayRemove([peak.peakName])
            ]) { [weak self] error in
                DispatchQueue.main.async {
                    if let error = error {
                        print("Не удалось отправить запрос подтверждения присутствия \(peak.peakName): \(error.localizedDescription)")
                    } else {
                        self?.removePendingConqueredPeak(peak)
                    }
                }
            }
        }
    }
    
    // MARK: - ДОБАВЛЕНО: Загрузка Маркетплейса
    func fetchMarketplaceItems() {
        marketplaceListener?.remove()
        
        marketplaceListener = db.collection("marketplace_items").addSnapshotListener { [weak self] snapshot, error in
            guard let self = self else { return }
            
            if let error = error {
                print("Ошибка загрузки маркетплейса: \(error.localizedDescription)")
                return
            }
            
            guard let documents = snapshot?.documents else { return }
            
            DispatchQueue.main.async {
                self.marketplaceItems = documents.compactMap { doc in
                    try? doc.data(as: MarketplaceItem.self)
                }
            }
        }
    }
    
    // MARK: - Слушатель профиля
    private func listenToCurrentUserProfile(uid: String) {
        currentUserListener?.remove()
        
        currentUserListener = db.collection("users").document(uid).addSnapshotListener { [weak self] snapshot, error in
            guard let self = self else { return }
            
            if let error = error {
                DispatchQueue.main.async {
                    self.errorMessage = "Ошибка обновления профиля: \(error.localizedDescription)"
                    self.authState = .unauthenticated
                }
                return
            }
            
            guard let document = snapshot, document.exists, let data = document.data() else {
                DispatchQueue.main.async {
                    self.currentUserData = nil
                    self.authState = .unauthenticated
                }
                return
            }
            
            DispatchQueue.main.async {
                self.currentUserData = self.dataMergingPendingPeaks(data, uid: uid)
                self.authState = .authenticated
                self.flushPendingConqueredPeaks()
                
                if let currentOnline = data["isOnline"] as? Bool, !currentOnline {
                    self.setUserOnlineStatus(uid: uid, isOnline: true)
                }
                
                self.listenToFriendRequests()
                
                let newFriendsIDs = data["friends"] as? [String] ?? []
                if newFriendsIDs != self.lastObservedFriendsList {
                    self.lastObservedFriendsList = newFriendsIDs
                    self.fetchFriendsDetails()
                }
            }
        }
    }
    
    // MARK: - Регистрация
    func register() {
        guard !email.isEmpty, !password.isEmpty, !username.isEmpty else {
            self.errorMessage = L10n.t("auth.fillAllFields")
            return
        }
        
        self.errorMessage = ""
        
        db.collection("users").whereField("username", isEqualTo: username).getDocuments { [weak self] snapshot, error in
            guard let self = self else { return }
            
            if let error = error {
                DispatchQueue.main.async { self.errorMessage = "Ошибка проверки никнейма: \(error.localizedDescription)" }
                return
            }
            
            if let documents = snapshot?.documents, !documents.isEmpty {
                DispatchQueue.main.async { self.errorMessage = L10n.t("auth.usernameTaken") }
                return
            }
            
            Auth.auth().createUser(withEmail: self.email, password: self.password) { [weak self] result, error in
                guard let self = self else { return }
                
                if let error = error {
                    DispatchQueue.main.async { self.errorMessage = error.localizedDescription }
                    return
                }
                
                guard let userId = result?.user.uid else { return }
                
                let userData: [String: Any] = [
                    "uid": userId,
                    "username": self.username,
                    "email": self.email,
                    "isOnline": true,
                    "conqueredPeaks": [String](),
                    "friends": [String](),
                    "reviews": [String](),
                    "achievements": [String](),
                    "favoritePeaks": [String]()
                ]
                
                self.db.collection("users").document(userId).setData(userData) { error in
                    if let error = error {
                        DispatchQueue.main.async { self.errorMessage = "Ошибка сохранения данных: \(error.localizedDescription)" }
                        return
                    }
                    print("Пользователь \(self.username) успешно зарегистрирован!")
                }
            }
        }
    }
    
    // MARK: - Вход
    func login() {
        guard !email.isEmpty, !password.isEmpty else {
            self.errorMessage = L10n.t("auth.fillEmailPassword")
            return
        }
        self.errorMessage = ""
        
        Auth.auth().signIn(withEmail: email, password: password) { _, error in
            if let error = error {
                DispatchQueue.main.async { self.errorMessage = error.localizedDescription }
            }
        }
    }
    
    // MARK: - Выход
    func signOut() {
        guard let currentUID = Auth.auth().currentUser?.uid else { return }
        
        setUserOnlineStatus(uid: currentUID, isOnline: false)
        
        do {
            try Auth.auth().signOut()
            DispatchQueue.main.async {
                self.cleanAllListeners()
                self.currentUserData = nil
                self.friendsList = []
                self.marketplaceItems = [] // ДОБАВЛЕНО
                self.lastObservedFriendsList = []
                self.authState = .unauthenticated
                self.email = ""
                self.password = ""
                self.username = ""
                self.errorMessage = ""
            }
        } catch let error {
            DispatchQueue.main.async { self.errorMessage = "Ошибка при выходе: \(error.localizedDescription)" }
        }
    }
    
    // MARK: - Друзья
    func fetchFriendsDetails() {
            let friendsUIDs = self.lastObservedFriendsList
            
            guard !friendsUIDs.isEmpty else {
                DispatchQueue.main.async { self.friendsList = [] }
                return
            }
            
            friendsListener?.remove()
            
            // 'in' в Firestore поддерживает максимум 10 элементов
            // Когда у пользователя будет больше 10 друзей, этот массив нужно будет разбивать на чанки (chunking)
            friendsListener = db.collection("users")
                .whereField(FieldPath.documentID(), in: friendsUIDs)
                .addSnapshotListener { [weak self] snapshot, error in
                    guard let self = self else { return }
                    
                    if let error = error {
                        print("Ошибка прослушивания статусов друзей: \(error.localizedDescription)")
                        return
                    }
                    
                    guard let documents = snapshot?.documents else { return }
                    
                    // 1. Получаем список UID реально существующих аккаунтов, которые вернула база
                    let foundUIDs = documents.map { $0.documentID }
                    
                    // 2. Вычисляем "фантомов": ищем UID, которые есть в нашем массиве, но которых нет в базе
                    let phantomUIDs = friendsUIDs.filter { !foundUIDs.contains($0) }
                    
                    // 3. Если найдены удаленные аккаунты — триггерим их удаление из профиля пользователя
                    if !phantomUIDs.isEmpty, let currentUID = Auth.auth().currentUser?.uid {
                        self.removePhantomFriends(phantomUIDs: phantomUIDs, currentUID: currentUID)
                    }
                    
                    // 4. Собираем живых друзей для UI
                    let loadedFriends = documents.map { doc -> FriendModel in
                        let data = doc.data()
                        let uid = doc.documentID
                        let name = data["username"] as? String ?? L10n.t("profile.unnamed")
                        let online = data["isOnline"] as? Bool ?? false
                        
                        return FriendModel(id: uid, username: name, isOnline: online)
                    }
                    
                    DispatchQueue.main.async {
                        self.friendsList = loadedFriends.sorted(by: { $0.username < $1.username })
                    }
                }
        }
    
    private func removePhantomFriends(phantomUIDs: [String], currentUID: String) {
            let currentUserRef = db.collection("users").document(currentUID)
            
            // FieldValue.arrayRemove автоматически найдет и удалит эти строки из массива в Firestore
            currentUserRef.updateData([
                "friends": FieldValue.arrayRemove(phantomUIDs)
            ]) { error in
                if let error = error {
                    print("Ошибка при очистке фантомных друзей: \(error.localizedDescription)")
                } else {
                    print("🧹 Фантомные друзья успешно вычищены из базы: \(phantomUIDs)")
                }
            }
    }
    
    private func setUserOnlineStatus(uid: String, isOnline: Bool) {
        db.collection("users").document(uid).updateData(["isOnline": isOnline]) { error in
            if let error = error { print("Не удалось обновить статус сети: \(error.localizedDescription)") }
        }
    }
    
    func sendFriendRequest(to targetUsername: String, completion: @escaping (Bool, String) -> Void) {
        let cleanedUsername = targetUsername.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !cleanedUsername.isEmpty else {
            completion(false, L10n.t("friends.enterNickname"))
            return
        }
        
        guard let currentUID = Auth.auth().currentUser?.uid,
              let currentUsername = currentUserData?["username"] as? String else {
            completion(false, L10n.t("auth.authError"))
            return
        }
        
        if cleanedUsername == currentUsername {
            completion(false, L10n.t("friends.cantAddSelf"))
            return
        }
        
        db.collection("users").whereField("username", isEqualTo: cleanedUsername).getDocuments { [weak self] snapshot, error in
            guard let self = self else { return }
            
            if let error = error {
                completion(false, "Ошибка поиска: \(error.localizedDescription)")
                return
            }
            
            guard let documents = snapshot?.documents, let targetDoc = documents.first else {
                completion(false, L10n.formatted("friends.notFound", cleanedUsername))
                return
            }
            
            let targetUID = targetDoc.documentID
            
            let currentFriends = self.currentUserData?["friends"] as? [String] ?? []
            if currentFriends.contains(targetUID) {
                completion(false, L10n.t("friends.alreadyFriends"))
                return
            }
            
            self.db.collection("friend_requests")
                .whereField("fromID", isEqualTo: currentUID)
                .whereField("toID", isEqualTo: targetUID)
                .whereField("status", isEqualTo: "pending")
                .getDocuments { requestSnapshot, requestError in
                    
                    if let documents = requestSnapshot?.documents, !documents.isEmpty {
                        completion(false, L10n.t("friends.requestAlreadySent"))
                        return
                    }
                    
                    let requestData: [String: Any] = [
                        "fromID": currentUID,
                        "fromUsername": currentUsername,
                        "toID": targetUID,
                        "status": "pending",
                        "timestamp": FieldValue.serverTimestamp()
                    ]
                    
                    self.db.collection("friend_requests").addDocument(data: requestData) { error in
                        if let error = error {
                            completion(false, "Не удалось отправить запрос: \(error.localizedDescription)")
                        } else {
                            completion(true, L10n.formatted("friends.requestSent", cleanedUsername))
                        }
                    }
                }
        }
    }
    
    func listenToFriendRequests() {
        guard let currentUID = Auth.auth().currentUser?.uid else { return }
        
        requestsListener?.remove()
        
        requestsListener = db.collection("friend_requests")
            .whereField("toID", isEqualTo: currentUID)
            .whereField("status", isEqualTo: "pending")
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }
                
                if let error = error {
                    print("Ошибка прослушивания уведомлений: \(error.localizedDescription)")
                    return
                }
                
                guard let documents = snapshot?.documents else { return }
                
                DispatchQueue.main.async {
                    self.incomingRequests = documents.map { doc in
                        var data = doc.data()
                        data["id"] = doc.documentID
                        return data
                    }
                }
            }
    }
    
    func stopListeningToRequests() {
        requestsListener?.remove()
        incomingRequests = []
    }
    
    func acceptFriendRequest(request: [String: Any], completion: @escaping (Bool, String) -> Void) {
        guard let requestID = request["id"] as? String,
              let fromUID = request["fromID"] as? String,
              let currentUID = Auth.auth().currentUser?.uid else {
            completion(false, L10n.t("friends.badRequestData"))
            return
        }
        
        let batch = db.batch()
        
        let currentUserRef = db.collection("users").document(currentUID)
        batch.updateData(["friends": FieldValue.arrayUnion([fromUID])], forDocument: currentUserRef)
        
        let senderUserRef = db.collection("users").document(fromUID)
        batch.updateData(["friends": FieldValue.arrayUnion([currentUID])], forDocument: senderUserRef)
        
        let requestRef = db.collection("friend_requests").document(requestID)
        batch.deleteDocument(requestRef)
        
        batch.commit { error in
            if let error = error {
                completion(false, "Ошибка подтверждения: \(error.localizedDescription)")
            } else {
                completion(true, L10n.t("friends.accepted"))
            }
        }
    }
    
    func rejectFriendRequest(request: [String: Any]) {
        guard let requestID = request["id"] as? String else { return }
        
        db.collection("friend_requests").document(requestID).delete { error in
            if let error = error { print("Ошибка отклонения запроса: \(error.localizedDescription)") }
        }
    }
    
    func markPeakAsConquered(_ peakName: String, completion: @escaping (Bool, String) -> Void) {
        guard let currentUID = Auth.auth().currentUser?.uid else {
            completion(false, L10n.t("auth.authError"))
            return
        }
        
        let cleanedPeakName = peakName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanedPeakName.isEmpty else {
            completion(false, L10n.t("map.emptyPeakName"))
            return
        }
        
        if conqueredPeakNames.contains(cleanedPeakName) {
            completion(false, L10n.t("map.peakAlreadyAdded"))
            return
        }
        
        if hasPendingConqueredPeak(uid: currentUID, peakName: cleanedPeakName) {
            addConqueredPeakLocally(cleanedPeakName)
            completion(true, L10n.t("map.peakPending"))
            return
        }
        
        enqueuePendingConqueredPeak(uid: currentUID, peakName: cleanedPeakName)
        addConqueredPeakLocally(cleanedPeakName)
        flushPendingConqueredPeaks()
        
        let message = isOnline
            ? L10n.t("map.peakAdded")
            : L10n.t("map.peakSavedOffline")
        completion(true, message)
    }
    
    func toggleFavorite(_ peakName: String, completion: @escaping (Bool, String) -> Void) {
        guard let currentUID = Auth.auth().currentUser?.uid else {
            completion(false, L10n.t("auth.authError"))
            return
        }
        
        let cleanedPeakName = peakName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanedPeakName.isEmpty else {
            completion(false, L10n.t("map.emptyPeakName"))
            return
        }
        
        // Уже покорённые пики нельзя добавить в избранное
        if conqueredPeakNames.contains(cleanedPeakName) {
            completion(false, L10n.t("map.peakAlreadyAdded"))
            return
        }
        
        let isCurrentlyFavorite = favoritePeakNames.contains(cleanedPeakName)
        let update: [String: Any] = [
            "favoritePeaks": isCurrentlyFavorite
                ? FieldValue.arrayRemove([cleanedPeakName])
                : FieldValue.arrayUnion([cleanedPeakName])
        ]
        
        // Оптимистично обновляем локально сразу, чтобы UI не ждал сеть
        var data = currentUserData ?? [:]
        var favorites = data["favoritePeaks"] as? [String] ?? []
        if isCurrentlyFavorite {
            favorites.removeAll { $0 == cleanedPeakName }
        } else {
            favorites.append(cleanedPeakName)
        }
        data["favoritePeaks"] = favorites
        currentUserData = data
        
        db.collection("users").document(currentUID).updateData(update) { error in
            if let error = error {
                print("Не удалось обновить избранное: \(error.localizedDescription)")
            }
        }
        
        completion(true, isCurrentlyFavorite ? L10n.t("map.removedFromFavorites") : L10n.t("map.addedToFavorites"))
    }
}
