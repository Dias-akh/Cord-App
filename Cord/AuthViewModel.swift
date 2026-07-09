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
    let id: String         // UID из Firebase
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
    
    // НОВОЕ: Готовый список друзей с детальной информацией (username, онлайн-статус)
    @Published var friendsList: [FriendModel] = []
    
    // Оставляем вычисляемое свойство для обратной совместимости, если потребуется
    var isFullyRegistered: Bool {
        get { authState == .authenticated }
        set { authState = newValue ? .authenticated : .unauthenticated }
    }
    
    private let db = Firestore.firestore()
    private var authListenerHandle: AuthStateDidChangeListenerHandle?
    private var requestsListener: ListenerRegistration?
    private var friendsListener: ListenerRegistration? // НОВОЕ: Слушатель изменений статуса друзей
    
    // MARK: - Инициализатор (Автоматическая проверка сессии)
    init() {
        // Настраиваем слушатель сессии Firebase при старте объекта
        self.authListenerHandle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            guard let self = self else { return }
            
            if let user = user {
                // Пользователь авторизован в Firebase Auth — загружаем его профиль из БД
                self.checkUserRegistrationStatus(uid: user.uid)
            } else {
                // Сессии нет, сбрасываем данные и отправляем на экран входа
                DispatchQueue.main.async {
                    self.currentUserData = nil
                    self.friendsList = []
                    self.authState = .unauthenticated
                }
            }
        }
    }
    
    deinit {
        // Удаляем слушатели при уничтожении модели для предотвращения утечек памяти
        if let handle = authListenerHandle {
            Auth.auth().removeStateDidChangeListener(handle)
        }
        requestsListener?.remove()
        friendsListener?.remove()
    }
    
    // MARK: - Загрузка профиля из Firestore и проверка статуса
    private func checkUserRegistrationStatus(uid: String) {
        self.db.collection("users").document(uid).getDocument { [weak self] snapshot, error in
            guard let self = self else { return }
            
            if let error = error {
                DispatchQueue.main.async {
                    self.errorMessage = "Ошибка загрузки профиля: \(error.localizedDescription)"
                    self.authState = .unauthenticated
                }
                return
            }
            
            DispatchQueue.main.async {
                if let document = snapshot, document.exists, let data = document.data() {
                    // Документ существует — сохраняем данные в модель и пускаем на карту
                    self.currentUserData = data
                    self.authState = .authenticated
                    
                    // Устанавливаем статус "В сети" для текущего пользователя в Firestore
                    self.setUserOnlineStatus(uid: uid, isOnline: true)
                    
                    // Автоматически запускаем прослушивание запросов при успешном входе
                    self.listenToFriendRequests()
                    
                    // ИСПРАВЛЕНО: Автоматически подгружаем живую информацию по друзьям
                    self.fetchFriendsDetails()
                } else {
                    // Документа нет в БД — сбрасываем состояние
                    self.currentUserData = nil
                    self.authState = .unauthenticated
                }
            }
        }
    }
    
    // MARK: - Регистрация нового пользователя с проверкой уникальности никнейма
    func register() {
        guard !email.isEmpty, !password.isEmpty, !username.isEmpty else {
            self.errorMessage = "Заполните все поля"
            return
        }
        
        self.errorMessage = ""
        
        // 1. Проверяем, существует ли уже пользователь с таким username
        db.collection("users").whereField("username", isEqualTo: username).getDocuments { [weak self] snapshot, error in
            guard let self = self else { return }
            
            if let error = error {
                DispatchQueue.main.async {
                    self.errorMessage = "Ошибка проверки никнейма: \(error.localizedDescription)"
                }
                return
            }
            
            // Если snapshot не пустой, значит юзер с таким именем уже есть в БД
            if let documents = snapshot?.documents, !documents.isEmpty {
                DispatchQueue.main.async {
                    self.errorMessage = "Этот никнейм уже занят. Придумайте другой."
                }
                return
            }
            
            // 2. Если никнейм свободен, продолжаем стандартную регистрацию
            Auth.auth().createUser(withEmail: self.email, password: self.password) { [weak self] result, error in
                guard let self = self else { return }
                
                if let error = error {
                    DispatchQueue.main.async {
                        self.errorMessage = error.localizedDescription
                    }
                    return
                }
                
                guard let userId = result?.user.uid else { return }
                
                let userData: [String: Any] = [
                    "uid": userId,
                    "username": self.username,
                    "email": self.email,
                    "isOnline": true, // Устанавливаем онлайн при регистрации
                    "conqueredPeaks": [String](),
                    "friends": [String](),
                    "reviews": [String](),
                    "achievements": [String]()
                ]
                
                self.db.collection("users").document(userId).setData(userData) { error in
                    if let error = error {
                        DispatchQueue.main.async {
                            self.errorMessage = "Ошибка сохранения данных: \(error.localizedDescription)"
                        }
                        return
                    }
                    
                    DispatchQueue.main.async {
                        self.currentUserData = userData
                        self.authState = .authenticated
                        self.listenToFriendRequests()
                        self.fetchFriendsDetails()
                        print("Пользователь \(self.username) успешно зарегистрирован!")
                    }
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
        
        Auth.auth().signIn(withEmail: email, password: password) { [weak self] result, error in
            guard let self = self else { return }
            
            if let error = error {
                DispatchQueue.main.async {
                    self.errorMessage = error.localizedDescription
                }
                return
            }
            
            // Данные профиля автоматически подгрузятся через слушатель `addStateDidChangeListener`
            print("Пользователь успешно вошел: \(result?.user.email ?? "")")
        }
    }
    
    // MARK: - Выход из аккаунта
    func signOut() {
        guard let currentUID = Auth.auth().currentUser?.uid else { return }
        
        // Перед выходом меняем статус на "Не в сети"
        setUserOnlineStatus(uid: currentUID, isOnline: false)
        
        do {
            try Auth.auth().signOut()
            DispatchQueue.main.async {
                // Закрываем активные потоки прослушивания БД при логауте
                self.stopListeningToRequests()
                self.friendsListener?.remove()
                
                self.currentUserData = nil
                self.friendsList = []
                self.authState = .unauthenticated
                self.email = ""
                self.password = ""
                self.username = ""
                self.errorMessage = ""
            }
        } catch let error {
            DispatchQueue.main.async {
                self.errorMessage = "Ошибка при выходе: \(error.localizedDescription)"
            }
        }
    }
    
    // MARK: - ИСПРАВЛЕНО: Живой слушатель деталей и статуса друзей
    func fetchFriendsDetails() {
        // Извлекаем массив UID друзей из сохраненного документа пользователя
        guard let friendsUIDs = currentUserData?["friends"] as? [String], !friendsUIDs.isEmpty else {
            DispatchQueue.main.async {
                self.friendsList = []
            }
            return
        }
        
        friendsListener?.remove()
        
        // Запускаем реактивное слушание документов всех друзей, чьи UID находятся в массиве
        friendsListener = db.collection("users").whereField("uid", in: friendsUIDs).addSnapshotListener { [weak self] snapshot, error in
            guard let self = self else { return }
            
            if let error = error {
                print("Ошибка прослушивания статусов друзей: \(error.localizedDescription)")
                return
            }
            
            guard let documents = snapshot?.documents else { return }
            
            // Маппим полученные документы в нашу структуру FriendModel
            let loadedFriends = documents.map { doc -> FriendModel in
                let data = doc.data()
                let uid = data["uid"] as? String ?? doc.documentID
                let name = data["username"] as? String ?? "Без имени"
                let online = data["isOnline"] as? Bool ?? false
                
                return FriendModel(id: uid, username: name, isOnline: online)
            }
            
            DispatchQueue.main.async {
                self.friendsList = loadedFriends
            }
        }
    }
    
    // Вспомогательный метод изменения статуса присутствия текущего юзера
    private func setUserOnlineStatus(uid: String, isOnline: Bool) {
        db.collection("users").document(uid).updateData(["isOnline": isOnline]) { error in
            if let error = error {
                print("Не удалось обновить статус сети: \(error.localizedDescription)")
            }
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
                        completion(false, "Запрос этому пользователю уже отправлен и ожидает подтверждения")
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
        
        batch.commit { [weak self] error in
            if let error = error {
                completion(false, "Ошибка подтверждения: \(error.localizedDescription)")
            } else {
                // Обновляем локальные данные профиля, чтобы триггернуть пересчет подгрузки деталей
                if var data = self?.currentUserData {
                    var friends = data["friends"] as? [String] ?? []
                    friends.append(fromUID)
                    data["friends"] = friends
                    self?.currentUserData = data
                }
                
                // Перезапускаем слушатель с обновленным списком UID
                self?.fetchFriendsDetails()
                
                completion(true, "Запрос принят! Вы теперь друзья.")
            }
        }
    }
    
    // MARK: - Отклонение запроса в друзья
    func rejectFriendRequest(request: [String: Any]) {
        guard let requestID = request["id"] as? String else { return }
        
        db.collection("friend_requests").document(requestID).delete { error in
            if let error = error {
                print("Ошибка отклонения запроса: \(error.localizedDescription)")
            }
        }
    }
}
