import SwiftUI
import Firebase
import FirebaseFirestore
import FirebaseAuth

struct AccountSettingsView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @Environment(\.dismiss) var dismiss
    
    // Локальные состояния для текстовых полей
    @State private var username: String = ""
    @State private var email: String = ""
    @State private var isSaving: Bool = false
    
    // Храним исходное имя, чтобы понять, изменилось ли оно
    @State private var initialUsername: String = ""
    // Состояние для показа предупреждения
    @State private var showDiscardAlert: Bool = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Темный фон
                Color(red: 0.07, green: 0.07, blue: 0.07)
                    .ignoresSafeArea()
                    .onTapGesture {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
                
                VStack(spacing: 24) {
                    
                    // СЕКЦИЯ: ЛИЧНЫЕ ДАННЫЕ
                    VStack(alignment: .leading, spacing: 8) {
                        Text("ЛИЧНЫЕ ДАННЫЕ")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.white.opacity(0.4))
                            .padding(.leading, 12)
                        
                        VStack(spacing: 0) {
                            // Поле ввода юзернейма
                            TextField("Имя пользователя", text: $username)
                                .foregroundColor(.white)
                                .autocorrectionDisabled()
                                .padding(.horizontal, 16)
                                .frame(height: 50)
                            
                            Divider()
                                .background(Color.white.opacity(0.1))
                                .padding(.horizontal, 16)
                            
                            // Поле ввода почты (отключено)
                            TextField("Email", text: $email)
                                .foregroundColor(.white.opacity(0.4))
                                .disabled(true)
                                .padding(.horizontal, 16)
                                .frame(height: 50)
                        }
                        .background(Color.white.opacity(0.05))
                        .cornerRadius(12)
                    }
                    
                    // СЕКЦИЯ: СОХРАНЕНИЕ
                    VStack(spacing: 0) {
                        Button(action: {
                            updateProfile()
                        }) {
                            HStack {
                                if isSaving {
                                    ProgressView().tint(.white)
                                        .padding(.trailing, 5)
                                }
                                Text("Сохранить изменения")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(Color(red: 0.2, green: 0.8, blue: 0.5))
                                Spacer()
                            }
                            .padding(.horizontal, 16)
                            .frame(height: 50)
                            .contentShape(Rectangle())
                        }
                        .disabled(isSaving || username.isEmpty)
                    }
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(12)
                    
                    // СЕКЦИЯ: ВЫХОД
                    VStack(spacing: 0) {
                        Button(action: {
                            viewModel.signOut()
                        }) {
                            HStack {
                                Text("Выйти из аккаунта")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.red)
                                Spacer()
                            }
                            .padding(.horizontal, 16)
                            .frame(height: 50)
                            .contentShape(Rectangle())
                        }
                    }
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(12)
                    
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.top, 20)
            }
            .navigationTitle("Настройки")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Закрыть") {
                        // Если имя изменилось — показываем предупреждение, иначе — закрываем сразу
                        if username != initialUsername {
                            showDiscardAlert = true
                        } else {
                            dismiss()
                        }
                    }
                    .foregroundColor(.white.opacity(0.6))
                }
            }
            .onAppear {
                let currentUsername = viewModel.currentUserData?["username"] as? String ?? ""
                self.username = currentUsername
                self.initialUsername = currentUsername // Запоминаем стартовое значение
                self.email = viewModel.currentUserData?["email"] as? String ?? ""
            }
            // Нативный Alert для несохраненных изменений
            .alert("Несохраненные изменения", isPresented: $showDiscardAlert) {
                Button("Сохранить") {
                    updateProfile()
                }
                Button("Не сохранять", role: .destructive) {
                    dismiss()
                }
                Button("Отмена", role: .cancel) {
                    // Просто закрывает алерт, оставляя пользователя на экране
                }
            } message: {
                Text("Вы изменили имя пользователя. Хотите сохранить изменения перед выходом?")
            }
        }
        .preferredColorScheme(.dark)
    }
    
    // MARK: - Логика обновления в Firebase
    private func updateProfile() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        isSaving = true
                
        let db = Firestore.firestore()
        db.collection("users").document(userId).updateData([
            "username": username
        ]) { error in
            isSaving = false
            if let error = error {
                print("Ошибка обновления: \(error.localizedDescription)")
            } else {
                print("Профиль успешно обновлен в БД!")
                
                DispatchQueue.main.async {
                    if var userData = viewModel.currentUserData {
                        userData["username"] = username
                        viewModel.currentUserData = userData
                    }
                    dismiss()
                }
            }
        }
    }
}

#Preview {
    AccountSettingsView()
        .environmentObject(AuthViewModel())
}
