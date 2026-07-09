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

class AuthViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var username = ""
    
    @Published var errorMessage = ""
    
    // Переключаем логику на новое состояние (по умолчанию — проверка)
    @Published var authState: AuthState = .checking
    
    // Оставляем вычисляемое свойство для обратной совместимости, если потребуется
    var isFullyRegistered: Bool {
        get { authState == .authenticated }
        set { authState = newValue ? .authenticated : .unauthenticated }
    }
    
    private let db = Firestore.firestore()
    private var authListenerHandle: AuthStateDidChangeListenerHandle?
    
    // MARK: - Инициализатор (Автоматическая проверка сессии)
    init() {
        // Настраиваем слушатель сессии Firebase при старте объекта
        self.authListenerHandle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            guard let self = self else { return }
            
            if let user = user {
                // Пользователь уже авторизован в системе, проверяем его профиль в БД
                self.checkUserRegistrationStatus(uid: user.uid)
            } else {
                // Сессии нет, убираем сплэш-скрин и показываем экраны авторизации
                DispatchQueue.main.async {
                    self.authState = .unauthenticated
                }
            }
        }
    }
    
    deinit {
        // Удаляем слушатель при уничтожении модели для предотвращения утечек памяти
        if let handle = authListenerHandle {
            Auth.auth().removeStateDidChangeListener(handle)
        }
    }
    
    // MARK: - Проверка наличия профиля в Firestore
    private func checkUserRegistrationStatus(uid: String) {
        self.db.collection("users").document(uid).getDocument { [weak self] snapshot, error in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                if let document = snapshot, document.exists {
                    // Документ в Firestore существует — пускаем пользователя в приложение
                    self.authState = .authenticated
                } else {
                    // Документа нет (например, произошел сбой при регистрации), оставляем на входе
                    self.authState = .unauthenticated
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
        
        Auth.auth().createUser(withEmail: email, password: password) { [weak self] result, error in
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
                "conqueredPeaks": [String](),
                "friends": [String]()
            ]
            
            self.db.collection("users").document(userId).setData(userData) { error in
                if let error = error {
                    DispatchQueue.main.async {
                        self.errorMessage = "Ошибка сохранения данных: \(error.localizedDescription)"
                    }
                    return
                }
                
                DispatchQueue.main.async {
                    self.authState = .authenticated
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
        
        Auth.auth().signIn(withEmail: email, password: password) { [weak self] result, error in
            guard let self = self else { return }
            
            if let error = error {
                DispatchQueue.main.async {
                    self.errorMessage = error.localizedDescription
                }
                return
            }
            
            DispatchQueue.main.async {
                self.authState = .authenticated
                print("Пользователь успешно вошел: \(result?.user.email ?? "")")
            }
        }
    }
    
    // MARK: - Выход из аккаунта (Пригодится для кнопки в Профиле)
    func signOut() {
        do {
            try Auth.auth().signOut()
            DispatchQueue.main.async {
                self.authState = .unauthenticated
                self.email = ""
                self.password = ""
                self.username = ""
            }
        } catch let error {
            DispatchQueue.main.async {
                self.errorMessage = "Ошибка при выходе: \(error.localizedDescription)"
            }
        }
    }
}
