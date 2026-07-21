import SwiftUI

struct RescueConfirmationView: View {
    var onDismiss: () -> Void
    
    var body: some View {
        ZStack {
            Color.green.opacity(0.95).ignoresSafeArea()
            VStack(spacing: 24) {
                Image(systemName: "checkmark.shield.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.white)
                Text("Сигнал передан")
                    .font(.title).bold()
                    .foregroundColor(.white)
                Text("Ваши координаты переданы. Оставайтесь на текущем месте - это поможет вас быстрее найти.")
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white)
                    .padding(.horizontal, 32)
                
                Button("Понятно") { onDismiss() }
                    .padding()
                    .background(Color.white)
                    .foregroundColor(.green)
                    .cornerRadius(12)
            }
        }
    }
}//
//  RescueConfirmationView.swift
//  Cord
//
//  Created by Dauren on 7/17/26.
//

