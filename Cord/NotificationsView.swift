import SwiftUI

struct NotificationsView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @Environment(\.dismiss) var dismiss // Закрывает модальное окно
    
    // Переменные для всплывающего алерта (сообщения)
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        ZStack {
            // ФОН
            Color(red: 0.07, green: 0.07, blue: 0.07).ignoresSafeArea()
            
            VStack(spacing: 0) {
                // ВЕРХНЯЯ ПАНЕЛЬ
                HStack {
                    Image(systemName: "xmark").opacity(0).font(.title3)
                    Spacer()
                    Text(L10n.t("notifications.title"))
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .font(.title3)
                            .foregroundColor(.white.opacity(0.6))
                            .frame(width: 30, height: 30)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 20)
                
                // СПИСОК УВЕДОМЛЕНИЙ
                if viewModel.incomingRequests.isEmpty {
                    Spacer()
                    VStack(spacing: 12) {
                        Image(systemName: "bell.slash.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.white.opacity(0.15))
                        Text(L10n.t("notifications.empty"))
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.4))
                    }
                    Spacer()
                } else {
                    ScrollView {
                        VStack(spacing: 16) {
                            ForEach(viewModel.incomingRequests.indices, id: \.self) { index in
                                // Защита от выхода за границы массива при быстром удалении элементов бэкендом
                                if index < viewModel.incomingRequests.count {
                                    let request = viewModel.incomingRequests[index]
                                    let senderName = request["fromUsername"] as? String ?? L10n.t("friends.defaultUser")
                                    
                                    HStack(spacing: 16) {
                                        Circle()
                                            .fill(Color.white.opacity(0.08))
                                            .frame(width: 45, height: 45)
                                            .overlay(
                                                Image(systemName: "person.fill")
                                                    .foregroundColor(.white.opacity(0.4))
                                            )
                                        
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("@\(senderName)")
                                                .font(.system(size: 16, weight: .semibold))
                                                .foregroundColor(.white)
                                            Text(L10n.t("friends.wantsToAdd"))
                                                .font(.system(size: 13))
                                                .foregroundColor(.white.opacity(0.5))
                                        }
                                        
                                        Spacer()
                                        
                                        HStack(spacing: 10) {
                                            // ИСПРАВЛЕНО: Кнопка Принять теперь обрабатывает ответ бэкенда через completion
                                            Button(action: {
                                                viewModel.acceptFriendRequest(request: request) { success, message in
                                                    // Записываем сообщение от Firebase и показываем алерт
                                                    alertMessage = message
                                                    showAlert = true
                                                }
                                            }) {
                                                Text(L10n.t("friends.accept"))
                                                    .font(.system(size: 13, weight: .bold))
                                                    .foregroundColor(.black)
                                                    .frame(minWidth: 75, minHeight: 32)
                                                    .padding(.horizontal, 8)
                                                    .background(Color(red: 0.2, green: 0.8, blue: 0.5))
                                                    .cornerRadius(10)
                                            }
                                            
                                            // Кнопка Отклонить
                                            Button(action: {
                                                viewModel.rejectFriendRequest(request: request)
                                            }) {
                                                Image(systemName: "xmark")
                                                    .font(.system(size: 14, weight: .medium))
                                                    .foregroundColor(.white.opacity(0.5))
                                                    .frame(width: 32, height: 32)
                                                    .background(Color.white.opacity(0.05))
                                                    .cornerRadius(10)
                                            }
                                        }
                                    }
                                    .padding(16)
                                    .background(Color.white.opacity(0.03))
                                    .cornerRadius(20)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(Color.white.opacity(0.05), lineWidth: 1)
                                    )
                                }
                            }
                        }
                        .padding(.horizontal, 24)
                    }
                }
            }
        }
        // ИСПРАВЛЕНО: Всплывающее окно для вывода статуса добавления в друзья
        .alert(isPresented: $showAlert) {
            Alert(
                title: Text(L10n.t("friends.title")),
                message: Text(alertMessage),
                dismissButton: .default(Text(L10n.t("common.ok")))
            )
        }
    }
}

#Preview {
    let mockVM = AuthViewModel()
    mockVM.incomingRequests = [
        ["fromUsername": "Chingis", "fromID": "123", "id": "req1"],
        ["fromUsername": "Arman", "fromID": "456", "id": "req2"]
    ]
    return NotificationsView()
        .environmentObject(mockVM)
}
