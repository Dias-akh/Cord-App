//
//  BrandingFooterView.swift
//  Обязательный брендинг внизу карточки: логотип, ватермарка, QR-код на приложение.
//

import SwiftUI
import CoreImage.CIFilterBuiltins

struct BrandingFooterView: View {
    var accent: Color
    var appName: String = "PeakTracker"                      // TODO: замените на реальное имя приложения
    var shareLink: String = "https://peaktracker.app/share"  // TODO: замените на реальную ссылку/диплинк

    var body: some View {
        HStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Image(systemName: "mountain.2.circle.fill")
                        .foregroundColor(accent)
                        .font(.system(size: 22))
                    Text(appName)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                }
                Text("Записано в \(appName)")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.6))
            }

            Spacer()

            if let qrImage = QRCodeGenerator.image(from: shareLink) {
                Image(uiImage: qrImage)
                    .interpolation(.none)
                    .resizable()
                    .frame(width: 68, height: 68)
                    .padding(6)
                    .background(Color.white)
                    .cornerRadius(10)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color.black.opacity(0.55))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
    }
}

/// Генератор QR-кода без сети (CoreImage), полностью локальный
enum QRCodeGenerator {
    static func image(from string: String) -> UIImage? {
        let context = CIContext()
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(string.utf8)
        filter.correctionLevel = "M"

        guard let outputImage = filter.outputImage else { return nil }
        let transform = CGAffineTransform(scaleX: 10, y: 10)
        let scaledImage = outputImage.transformed(by: transform)

        guard let cgImage = context.createCGImage(scaledImage, from: scaledImage.extent) else { return nil }
        return UIImage(cgImage: cgImage)
    }
}
