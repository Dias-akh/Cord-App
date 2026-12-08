import SwiftUI

/// Значок пика в стиле Cord: молочный круг с символом категории. Общий для главной карты и вкладки
/// «Маршруты». Категория берётся из `Peak.imageName`: водопады — капля, ледники — снежинка,
/// остальные — горы; технические вершины (`elite_peak`) чуть крупнее.
struct CordPeakIcon: View {
    let imageName: String
    var size: CGFloat? = nil

    static func symbol(for imageName: String) -> String {
        switch imageName {
        case "wata": "drop.fill"
        case "lednik": "snowflake"
        default: "mountain.2.fill"
        }
    }

    static func defaultSize(for imageName: String) -> CGFloat {
        imageName.hasPrefix("elite_peak") ? 26 : 22
    }

    var body: some View {
        let side = size ?? Self.defaultSize(for: imageName)
        Image(systemName: Self.symbol(for: imageName))
            .font(.system(size: side * 0.46, weight: .bold))
            .foregroundStyle(CordPalette.graphite)
            .frame(width: side, height: side)
            .background(CordPalette.milk, in: Circle())
            .overlay(Circle().stroke(CordPalette.graphite.opacity(0.6), lineWidth: 1))
            .shadow(color: .black.opacity(0.35), radius: 2, x: 0, y: 1)
    }
}
