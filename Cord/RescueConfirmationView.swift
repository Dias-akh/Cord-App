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
                Text(L10n.t("sos.signalSent"))
                    .font(.title).bold()
                    .foregroundColor(.white)
                Text(L10n.t("sos.signalSentMessage"))
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white)
                    .padding(.horizontal, 32)
                
                Button(L10n.t("sos.gotIt")) { onDismiss() }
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
