import SwiftUI

struct FriendsView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var usernameInput = ""
    @State private var statusMessage = ""
    @State private var isSuccess = false
    @State private var isLoading = false
    
    var body: some View {
        ZStack {
            Color(red: 0.07, green: 0.07, blue: 0.07)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // ВЕРХНЯЯ ПАНЕЛЬ (Хедер с обновленной кнопкой "Назад")
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 38, height: 38)
                            .background(Color.white.opacity(0.08))
                            .clipShape(Circle())
                    }
                    
                    Spacer()
                    
                    Text(L10n.t("friends.title"))
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    // Симметричный элемент для точной центровки заголовка
                    Color.clear
                        .frame(width: 38, height: 38)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 24)
        
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 28) {
                        
                        // БЛОК 1: ОТПРАВКА ЗАПРОСА
                        VStack(alignment: .leading, spacing: 14) {
                            Text(L10n.t("friends.addNew"))
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.white.opacity(0.3))
                                .padding(.leading, 4)
                            
                            HStack(spacing: 12) {
                                HStack(spacing: 6) {
                                    Text("@")
                                        .font(.system(size: 16, weight: .medium))
                                        .foregroundColor(.white.opacity(0.3))
                                    
                                    TextField(L10n.t("friends.usernamePlaceholder"), text: $usernameInput)
                                        .foregroundColor(.white)
                                        .font(.system(size: 15))
                                        .autocapitalization(.none)
                                        .disableAutocorrection(true)
                                        .submitLabel(.send)
                                        .onSubmit {
                                            if !usernameInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isLoading {
                                                sendRequest()
                                            }
                                        }
                                }
                                .padding(.horizontal, 16)
                                .frame(height: 48)
                                .background(Color.white.opacity(0.04))
                                .cornerRadius(14)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(Color.white.opacity(0.06), lineWidth: 1)
                                )
                                
                                Button(action: sendRequest) {
                                    ZStack {
                                        Color(red: 0.2, green: 0.8, blue: 0.5)
                                        if isLoading {
                                            ProgressView()
                                                .progressViewStyle(CircularProgressViewStyle(tint: .black))
                                        } else {
                                            Image(systemName: "plus")
                                                .font(.system(size: 18, weight: .bold))
                                                .foregroundColor(.black)
                                        }
                                    }
                                    .frame(width: 48, height: 48)
                                    .cornerRadius(14)
                                }
                                .disabled(usernameInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isLoading)
                            }
                            
                            if !statusMessage.isEmpty {
                                Text(statusMessage)
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(isSuccess ? Color(red: 0.2, green: 0.8, blue: 0.5) : .red)
                                    .padding(.leading, 4)
                            }
                        }
                        .padding(20)
                        .background(Color.white.opacity(0.02))
                        .cornerRadius(24)
                        .overlay(
                            RoundedRectangle(cornerRadius: 24)
                                .stroke(Color.white.opacity(0.04), lineWidth: 1)
                        )
                        
                        // БЛОК 2: СПИСОК ДРУЗЕЙ
                        VStack(alignment: .leading, spacing: 16) {
                            Text(L10n.t("friends.myFriends"))
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.white.opacity(0.3))
                                .padding(.leading, 4)
                            
                            if viewModel.friendsList.isEmpty {
                                VStack(spacing: 12) {
                                    Image(systemName: "person.2.fill")
                                        .font(.system(size: 32))
                                        .foregroundColor(.white.opacity(0.1))
                                    Text(L10n.t("friends.empty"))
                                        .font(.system(size: 14))
                                        .foregroundColor(.white.opacity(0.3))
                                        .multilineTextAlignment(.center)
                                        .lineSpacing(4)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 40)
                            } else {
                                VStack(spacing: 12) {
                                    ForEach(viewModel.friendsList) { friend in
                                        HStack(spacing: 14) {
                                            // Аватарка с индикатором статуса
                                            ZStack(alignment: .bottomTrailing) {
                                                Circle()
                                                    .fill(Color.white.opacity(0.06))
                                                    .frame(width: 44, height: 44)
                                                    .overlay(
                                                        Image(systemName: "person.fill")
                                                            .foregroundColor(.white.opacity(0.3))
                                                    )
                                                
                                                // Индикатор сети
                                                Circle()
                                                    .fill(friend.isOnline ? Color(red: 0.2, green: 0.8, blue: 0.5) : Color.gray)
                                                    .frame(width: 12, height: 12)
                                                    .overlay(Circle().stroke(Color(red: 0.07, green: 0.07, blue: 0.07), lineWidth: 2))
                                            }
                                            
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text("@\(friend.username)")
                                                    .font(.system(size: 15, weight: .semibold))
                                                    .foregroundColor(.white)
                                                
                                                Text(friend.isOnline ? L10n.t("friends.online") : L10n.t("friends.offline"))
                                                    .font(.system(size: 12))
                                                    .foregroundColor(friend.isOnline ? Color(red: 0.2, green: 0.8, blue: 0.5).opacity(0.8) : .white.opacity(0.3))
                                            }
                                            Spacer()
                                        }
                                        .padding(14)
                                        .background(Color.white.opacity(0.03))
                                        .cornerRadius(16)
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
        .navigationBarHidden(true)
        .onTapGesture {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
        .onAppear {
            viewModel.fetchFriendsDetails()
        }
    }
    
    private func sendRequest() {
        isLoading = true
        statusMessage = ""
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        
        viewModel.sendFriendRequest(to: usernameInput) { success, message in
            DispatchQueue.main.async {
                self.isLoading = false
                self.isSuccess = success
                self.statusMessage = message
                if success { usernameInput = "" }
            }
        }
    }
}
