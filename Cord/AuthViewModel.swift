import Foundation
import FirebaseAuth
import Combine
import FirebaseFirestore

class AuthViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var username = ""
    
    @Published var errorMessage = ""
    @Published var isFullyRegistered = false
    
    private let db = Firestore.firestore()
    
    // MARK: - Регистрация нового пользователя
    func register() {
        guard !email.isEmpty, !password.isEmpty, !username.isEmpty else {
            self.errorMessage = "Заполните все поля"
            return
        }
        
        // Очищаем прошлые ошибки перед новой попыткой
        self.errorMessage = ""
        
        Auth.auth().createUser(withEmail: email, password: password) { result, error in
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
                    self.isFullyRegistered = true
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
        
        // Очищаем прошлые ошибки перед новой попыткой
        self.errorMessage = ""
        
        Auth.auth().signIn(withEmail: email, password: password) { result, error in
            if let error = error {
                DispatchQueue.main.async {
                    self.errorMessage = error.localizedDescription
                }
                return
            }
            
            DispatchQueue.main.async {
                // Используем ту же переменную, чтобы SwiftUI понял, что пользователь внутри приложения
                self.isFullyRegistered = true
                print("Пользователь успешно вошел: \(result?.user.email ?? "")")
            }
        }
    }
}
