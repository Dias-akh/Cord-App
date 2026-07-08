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
    
    func register() {
        guard !email.isEmpty, !password.isEmpty, !username.isEmpty else {
            self.errorMessage = "Заполните все поля"
            return
        }
        
        Auth.auth().createUser(withEmail: email, password: password) { result, error in
            if let error = error {
                self.errorMessage = error.localizedDescription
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
                    self.errorMessage = "Ошибка сохранения данных: \(error.localizedDescription)"
                    return
                }
                
                DispatchQueue.main.async {
                    self.isFullyRegistered = true
                    print("Пользователь \(self.username) успешно зарегистрирован!")
                }
            }
        }
    }
}
