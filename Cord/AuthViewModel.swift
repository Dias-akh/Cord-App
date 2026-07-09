import Foundation
import FirebaseAuth
import Combine
import FirebaseFirestore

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

class AuthViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var username = ""
    
    @Published var errorMessage = ""
    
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
        
        // 2. Генерирует массив точек для графика на основе количества вершин.
        // Пока у нас нет дат покорения в БД, мы делаем плавный красивый график, стремящийся к итоговому числу.
        var peakStatisticsData: [Double] {
            let total = Double(conqueredPeaksCount)
            guard total > 0 else { return [0, 0, 0, 0] } // Если вершин нет, график лежит на нуле
            
            // Массив из 4 точек для красивой кривой, которая завершается текущим максимумом
            return [total * 0.2, total * 0.4, total * 0.7, total]
        }
    
    // Оставляем вычисляемое свойство для обратной совместимости, если потребуется
    var isFullyRegistered: Bool {
        get { authState == .authenticated }
        set { authState = newValue ? .authenticated : .unauthenticated }
    }
    
    private let db = Firestore.firestore()
    private var authListenerHandle: AuthStateDidChangeListenerHandle?
    private var currentUserListener: ListenerRegistration? // Живой слушатель профиля
    private var requestsListener: ListenerRegistration?
    private var friendsListener: ListenerRegistration?     // Живой слушатель статуса друзей
    
    // Внутренний кэш для отслеживания изменений в списке друзей и предотвращения deadlock
    private var lastObservedFriendsList: [String] = []
    
    // MARK: - Инициализатор (Автоматическая проверка сессии)
    init() {
        self.authListenerHandle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            guard let self = self else { return }
            
            if let user = user {
                // Пользователь авторизован в Firebase Auth — запускаем живое слушание профиля
                self.listenToCurrentUserProfile(uid: user.uid)
            } else {
                // Сессии нет, сбрасываем данные и очищаем всё
                DispatchQueue.main.async {
                    self.cleanAllListeners()
                    self.currentUserData = nil
                    self.friendsList = []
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
    }
    
    private func cleanAllListeners() {
        currentUserListener?.remove()
        requestsListener?.remove()
        friendsListener?.remove()
    }
    
    // MARK: - Слушатель профиля текущего пользователя в реальном времени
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
                self.currentUserData = data
                self.authState = .authenticated
                
                // Проставляем статус онлайн, если он равен false в БД
                if let currentOnline = data["isOnline"] as? Bool, !currentOnline {
                    self.setUserOnlineStatus(uid: uid, isOnline: true)
                }
                
                // Слушатель запросов безопасен, вызываем его напрямую
                self.listenToFriendRequests()
                
                // ЗАЩИТА ОТ БЕСКОНЕЧНОГО ЦИКЛА: Вызываем fetchFriendsDetails только если изменился сам состав друзей
                let newFriendsIDs = data["friends"] as? [String] ?? []
                if newFriendsIDs != self.lastObservedFriendsList {
                    self.lastObservedFriendsList = newFriendsIDs
                    self.fetchFriendsDetails()
                }
            }
        }
    }
    
    // MARK: - Регистрация нового пользователя
    func register() {
        guard !email.isEmpty, !password.isEmpty, !username.isEmpty else {
            self.errorMessage = "Заполните все поля"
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
                DispatchQueue.main.async { self.errorMessage = "Этот никнейм уже занят. Придумайте другой." }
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
                    "achievements": [String]()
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
    
    // MARK: - Вход существующего пользователя
    func login() {
        guard !email.isEmpty, !password.isEmpty else {
            self.errorMessage = "Заполните email и пароль"
            return
        }
        self.errorMessage = ""
        
        Auth.auth().signIn(withEmail: email, password: password) { _, error in
            if let error = error {
                DispatchQueue.main.async { self.errorMessage = error.localizedDescription }
            }
        }
    }
    
    // MARK: - Выход из аккаунта
    func signOut() {
        guard let currentUID = Auth.auth().currentUser?.uid else { return }
        
        setUserOnlineStatus(uid: currentUID, isOnline: false)
        
        do {
            try Auth.auth().signOut()
            DispatchQueue.main.async {
                self.cleanAllListeners()
                self.currentUserData = nil
                self.friendsList = []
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
    
    // MARK: - Живой слушатель деталей и статуса друзей через системный ID
    func fetchFriendsDetails() {
        let friendsUIDs = self.lastObservedFriendsList
        
        guard !friendsUIDs.isEmpty else {
            DispatchQueue.main.async { self.friendsList = [] }
            return
        }
        
        friendsListener?.remove()
        
        friendsListener = db.collection("users")
            .whereField(FieldPath.documentID(), in: friendsUIDs)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }
                
                if let error = error {
                    print("Ошибка прослушивания статусов друзей: \(error.localizedDescription)")
                    return
                }
                
                guard let documents = snapshot?.documents else { return }
                
                let loadedFriends = documents.map { doc -> FriendModel in
                    let data = doc.data()
                    let uid = doc.documentID // ID документа — гарантированный UID пользователя
                    let name = data["username"] as? String ?? "Без имени"
                    let online = data["isOnline"] as? Bool ?? false
                    
                    return FriendModel(id: uid, username: name, isOnline: online)
                }
                
                DispatchQueue.main.async {
                    // Сортируем список по алфавиту, чтобы ячейки не менялись местами при обновлении статуса сети
                    self.friendsList = loadedFriends.sorted(by: { $0.username < $1.username })
                }
            }
    }
    
    // Вспомогательный метод изменения статуса присутствия текущего юзера
    private func setUserOnlineStatus(uid: String, isOnline: Bool) {
        db.collection("users").document(uid).updateData(["isOnline": isOnline]) { error in
            if let error = error { print("Не удалось обновить статус сети: \(error.localizedDescription)") }
        }
    }
    
    // MARK: - Отправка запроса в друзья по username
    func sendFriendRequest(to targetUsername: String, completion: @escaping (Bool, String) -> Void) {
        let cleanedUsername = targetUsername.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !cleanedUsername.isEmpty else {
            completion(false, "Введите никнейм")
            return
        }
        
        guard let currentUID = Auth.auth().currentUser?.uid,
              let currentUsername = currentUserData?["username"] as? String else {
            completion(false, "Ошибка авторизации")
            return
        }
        
        if cleanedUsername == currentUsername {
            completion(false, "Вы не можете добавить самого себя")
            return
        }
        
        db.collection("users").whereField("username", isEqualTo: cleanedUsername).getDocuments { [weak self] snapshot, error in
            guard let self = self else { return }
            
            if let error = error {
                completion(false, "Ошибка поиска: \(error.localizedDescription)")
                return
            }
            
            guard let documents = snapshot?.documents, let targetDoc = documents.first else {
                completion(false, "Пользователь с никнеймом @\(cleanedUsername) не найден")
                return
            }
            
            let targetUID = targetDoc.documentID
            
            let currentFriends = self.currentUserData?["friends"] as? [String] ?? []
            if currentFriends.contains(targetUID) {
                completion(false, "Этот пользователь уже у вас в друзьях")
                return
            }
            
            self.db.collection("friend_requests")
                .whereField("fromID", isEqualTo: currentUID)
                .whereField("toID", isEqualTo: targetUID)
                .whereField("status", isEqualTo: "pending")
                .getDocuments { requestSnapshot, requestError in
                    
                    if let documents = requestSnapshot?.documents, !documents.isEmpty {
                        completion(false, "Запрос этому пользователю уже отправлен")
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
                            completion(true, "Запрос в друзья успешно отправлен @\(cleanedUsername)!")
                        }
                    }
                }
        }
    }
    
    // MARK: - Слушатель входящих запросов в реальном времени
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
    
    // MARK: - Принятие запроса в друзья
    func acceptFriendRequest(request: [String: Any], completion: @escaping (Bool, String) -> Void) {
        guard let requestID = request["id"] as? String,
              let fromUID = request["fromID"] as? String,
              let currentUID = Auth.auth().currentUser?.uid else {
            completion(false, "Ошибка данных запроса")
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
                completion(true, "Запрос принят! Вы теперь друзья.")
            }
        }
    }
    
    // MARK: - Отклонение запроса в друзья
    func rejectFriendRequest(request: [String: Any]) {
        guard let requestID = request["id"] as? String else { return }
        
        db.collection("friend_requests").document(requestID).delete { error in
            if let error = error { print("Ошибка отклонения запроса: \(error.localizedDescription)") }
        }
    }
}
