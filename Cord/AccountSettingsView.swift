import SwiftUI
import Firebase
import FirebaseFirestore
import FirebaseAuth
import LocalAuthentication // Для работы с Face ID

struct AccountSettingsView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @Environment(\.dismiss) var dismiss
    
    // Локальные состояния для текстовых полей
    @State private var username: String = ""
    @State private var email: String = ""
    @State private var isSaving: Bool = false
    
    // Храним исходное имя для проверки изменений
    @State private var initialUsername: String = ""
    @State private var showDiscardAlert: Bool = false
    
    // 1. БИОМЕТРИЯ: Сохраняем настройку Face ID в память устройства
    @AppStorage("isFaceIDEnabled") private var isFaceIDEnabled: Bool = false
    @AppStorage("appLanguage") private var appLanguage: String = AppLanguage.russian.rawValue
    
    // 2. СМЕНА ПАРОЛЯ: Состояния для алерта сброса пароля
    @State private var showResetAlert: Bool = false
    @State private var resetAlertMessage: String = ""
    
    // 3. УДАЛЕНИЕ АККАУНТА: Состояния для подтверждения удаления
    @State private var showDeleteConfirmation: Bool = false
    @State private var isDeleting: Bool = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Темный фон приложения
                Color(red: 0.07, green: 0.07, blue: 0.07)
                    .ignoresSafeArea()
                    .onTapGesture {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
                
                // Используем ScrollView, так как настроек стало больше
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 24) {
                        
                        // СЕКЦИЯ 1: ЛИЧНЫЕ ДАННЫЕ
                        VStack(alignment: .leading, spacing: 8) {
                            Text(L10n.t("settings.personalData"))
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.white.opacity(0.4))
                                .padding(.leading, 12)
                            
                            VStack(spacing: 0) {
                                TextField(L10n.t("auth.username"), text: $username)
                                    .foregroundColor(.white)
                                    .autocorrectionDisabled()
                                    .padding(.horizontal, 16)
                                    .frame(height: 50)
                                
                                Divider()
                                    .background(Color.white.opacity(0.1))
                                    .padding(.horizontal, 16)
                                
                                TextField(L10n.t("auth.email"), text: $email)
                                    .foregroundColor(.white.opacity(0.4))
                                    .disabled(true)
                                    .padding(.horizontal, 16)
                                    .frame(height: 50)
                            }
                            .background(Color.white.opacity(0.05))
                            .cornerRadius(12)
                        }
                        
                        // СЕКЦИЯ 2: БЕЗОПАСНОСТЬ И БИОМЕТРИЯ
                        VStack(alignment: .leading, spacing: 8) {
                            Text(L10n.t("settings.security"))
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.white.opacity(0.4))
                                .padding(.leading, 12)
                            
                            VStack(spacing: 0) {
                                // Тумблер Face ID
                                Toggle(isOn: $isFaceIDEnabled) {
                                    HStack {
                                        Image(systemName: "faceid")
                                            .foregroundColor(.white.opacity(0.7))
                                        Text(L10n.t("settings.faceId"))
                                            .foregroundColor(.white)
                                    }
                                }
                                .tint(Color(red: 0.2, green: 0.8, blue: 0.5)) // Твой зеленый
                                .padding(.horizontal, 16)
                                .frame(height: 50)
                                .onChange(of: isFaceIDEnabled) { oldValue, newValue in
                                    if newValue {
                                        authenticateFaceID() // Проверяем Face ID при включении
                                    }
                                }
                                
                                Divider()
                                    .background(Color.white.opacity(0.1))
                                    .padding(.horizontal, 16)
                                
                                // Кнопка сброса пароля
                                Button(action: {
                                    sendPasswordReset()
                                }) {
                                    HStack {
                                        Image(systemName: "lock.rotation")
                                        Text(L10n.t("settings.resetPassword"))
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .font(.system(size: 14))
                                            .foregroundColor(.white.opacity(0.3))
                                    }
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 16)
                                    .frame(height: 50)
                                }
                            }
                            .background(Color.white.opacity(0.05))
                            .cornerRadius(12)
                        }
                        
                        // СЕКЦИЯ 3: ЯЗЫК
                        VStack(alignment: .leading, spacing: 8) {
                            Text(L10n.t("settings.language"))
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.white.opacity(0.4))
                                .padding(.leading, 12)
                            
                            VStack(spacing: 0) {
                                Picker(selection: $appLanguage) {
                                    ForEach(AppLanguage.allCases) { language in
                                        Text(language.title).tag(language.rawValue)
                                    }
                                } label: {
                                    HStack {
                                        Image(systemName: "globe")
                                            .foregroundColor(.white.opacity(0.7))
                                        Text(L10n.t("settings.appLanguage"))
                                            .foregroundColor(.white)
                                    }
                                }
                                .pickerStyle(.menu)
                                .tint(.white)
                                .padding(.horizontal, 16)
                                .frame(height: 50)
                            }
                            .background(Color.white.opacity(0.05))
                            .cornerRadius(12)
                        }
                        
                        // СЕКЦИЯ 4: КОНФИДЕНЦИАЛЬНОСТЬ (Маст-хэв для App Store)
                        VStack(alignment: .leading, spacing: 8) {
                            Text(L10n.t("settings.about"))
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.white.opacity(0.4))
                                .padding(.leading, 12)
                            
                            VStack(spacing: 0) {
                                // Нативная ссылка на твой сайт с политикой конфиденциальности
                                Link(destination: URL(string: "https://your-privacy-policy-link.com")!) {
                                    HStack {
                                        Image(systemName: "doc.text")
                                        Text(L10n.t("settings.privacyPolicy"))
                                        Spacer()
                                        Image(systemName: "arrow.up.forward.app")
                                            .font(.system(size: 14))
                                            .foregroundColor(.white.opacity(0.3))
                                    }
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 16)
                                    .frame(height: 50)
                                }
                            }
                            .background(Color.white.opacity(0.05))
                            .cornerRadius(12)
                        }
                        
                        // СЕКЦИЯ 5: КНОПКА СОХРАНЕНИЯ ИЗМЕНЕНИЙ ИМЕНИ
                        VStack(spacing: 0) {
                            Button(action: {
                                updateProfile()
                            }) {
                                HStack {
                                    if isSaving {
                                        ProgressView().tint(.white)
                                            .padding(.trailing, 5)
                                    }
                                    Text(L10n.t("settings.saveChanges"))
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
                        
                        // СЕКЦИЯ 6: АККАУНТ (Выход и Удаление)
                        VStack(spacing: 0) {
                            // Кнопка Выхода
                            Button(action: {
                                viewModel.signOut()
                            }) {
                                HStack {
                                    Image(systemName: "rectangle.portrait.and.arrow.right")
                                    Text(L10n.t("settings.signOut"))
                                    Spacer()
                                }
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.red)
                                .padding(.horizontal, 16)
                                .frame(height: 50)
                                .contentShape(Rectangle())
                            }
                            
                            Divider()
                                .background(Color.white.opacity(0.1))
                                .padding(.horizontal, 16)
                            
                            // Кнопка Удаления Аккаунта
                            Button(action: {
                                showDeleteConfirmation = true
                            }) {
                                HStack {
                                    if isDeleting {
                                        ProgressView().tint(.red)
                                            .padding(.trailing, 5)
                                    }
                                    Image(systemName: "trash")
                                    Text(L10n.t("settings.deleteAccount"))
                                    Spacer()
                                }
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.red.opacity(0.8))
                                .padding(.horizontal, 16)
                                .frame(height: 50)
                                .contentShape(Rectangle())
                            }
                            .disabled(isDeleting)
                        }
                        .background(Color.white.opacity(0.05))
                        .cornerRadius(12)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 20)
                }
            }
            .navigationTitle(L10n.t("settings.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(L10n.t("common.close")) {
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
                self.initialUsername = currentUsername
                self.email = viewModel.currentUserData?["email"] as? String ?? ""
            }
            // АЛЕРТ: Выход без сохранения имени
            .alert(L10n.t("settings.unsavedTitle"), isPresented: $showDiscardAlert) {
                Button(L10n.t("common.save")) { updateProfile() }
                Button(L10n.t("settings.dontSave"), role: .destructive) { dismiss() }
                Button(L10n.t("common.cancel"), role: .cancel) {}
            } message: {
                Text(L10n.t("settings.unsavedMessage"))
            }
            // АЛЕРТ: Сообщение о сбросе пароля
            .alert(L10n.t("settings.passwordResetTitle"), isPresented: $showResetAlert) {
                Button(L10n.t("common.ok"), role: .cancel) {}
            } message: {
                Text(resetAlertMessage)
            }
            // АЛЕРТ: Подтверждение удаления аккаунта (App Store Guideline)
            .alert(L10n.t("settings.deleteTitle"), isPresented: $showDeleteConfirmation) {
                Button(L10n.t("common.delete"), role: .destructive) {
                    deleteAccount()
                }
                Button(L10n.t("common.cancel"), role: .cancel) {}
            } message: {
                Text(L10n.t("settings.deleteMessage"))
            }
        }
        .preferredColorScheme(.dark)
    }
    
    // MARK: ЛОГИКА Обновление профиля в Firebase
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
    
    // MARK: - ЛОГИКА: Сброс пароля через Firebase
    private func sendPasswordReset() {
        guard !email.isEmpty else { return }
        
        Auth.auth().sendPasswordReset(withEmail: email) { error in
            if let error = error {
                resetAlertMessage = L10n.formatted("error.generic", error.localizedDescription)
            } else {
                resetAlertMessage = L10n.formatted("settings.passwordResetSent", email)
            }
            showResetAlert = true
        }
    }
    
    // MARK: - ЛОГИКА: Удаление аккаунта из Firebase & Firestore
    private func deleteAccount() {
        guard let user = Auth.auth().currentUser else { return }
        isDeleting = true
        
        let db = Firestore.firestore()
        let userId = user.uid
        
        // 1. Сначала удаляем документ пользователя в Firestore
        db.collection("users").document(userId).delete { error in
            if let error = error {
                print("Ошибка удаления документа пользователя: \(error.localizedDescription)")
            }
            
            // 2. Затем удаляем самого пользователя из Firebase Auth
            user.delete { authError in
                isDeleting = false
                if authError != nil {
                    // Если пользователь давно не авторизовывался, Firebase потребует зайти в приложение заново (Re-authentication)
                    resetAlertMessage = L10n.t("settings.deleteNeedsRecentLogin")
                    showResetAlert = true
                } else {
                    print("Аккаунт успешно удален!")
                    viewModel.signOut() // Разлогиниваем и перенаправляем на экран входа
                    dismiss()
                }
            }
        }
    }
    
    // MARK: - ЛОГИКА: Проверка Face ID при активации тумблера
    private func authenticateFaceID() {
        let context = LAContext()
        
        // 1. Проверяем поддержку биометрии.
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil) {
            let reason = L10n.t("settings.faceIdReason")
            
            // 2. Вызываем системное окно авторизации
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, authenticationError in
                DispatchQueue.main.async {
                    if success {
                        print("Face ID успешно активирован!")
                    } else {
                        // Если пользователь отменил или Face ID не распознан — выключаем тумблер обратно
                        isFaceIDEnabled = false
                        print("Ошибка биометрии: \(authenticationError?.localizedDescription ?? "Неизвестная ошибка")")
                    }
                }
            }
        } else {
            // Устройство не поддерживает Face ID/Touch ID
            isFaceIDEnabled = false
            resetAlertMessage = L10n.t("settings.biometryUnavailable")
            showResetAlert = true
        }
    }
}

#Preview {
    AccountSettingsView()
        .environmentObject(AuthViewModel())
}
