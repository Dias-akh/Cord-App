import SwiftUI

/// Палитра Cord для экранов маршрутизации. Существующие экраны используют свои цвета напрямую;
/// здесь фирменные цвета собраны в одном месте для нового кода.
nonisolated enum CordPalette {
    /// Тёмный графит, фон.
    static let graphite = Color(cordHex: 0x0A0A0A)
    /// Графит карточек и панелей.
    static let graphiteRaised = Color(cordHex: 0x121212)
    /// Мятный акцент.
    static let mint = Color(cordHex: 0x88E2B5)
    /// Молочно-белый текст.
    static let milk = Color(cordHex: 0xF5F3EB)
    /// Вторичный серый текст.
    static let gray = Color(cordHex: 0x9CA3AF)

    // Шкалы маршрута: от спокойного мятного к красному.
    static let yellow = Color(cordHex: 0xF2D45C)
    static let orange = Color(cordHex: 0xF2994A)
    static let red = Color(cordHex: 0xEF5350)
    static let purple = Color(cordHex: 0xB04BD6)
}

private extension Color {
    nonisolated init(cordHex hex: UInt32) {
        self.init(red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255)
    }
}
