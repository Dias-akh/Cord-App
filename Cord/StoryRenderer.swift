//
//  StoryRenderer.swift
//  Локальный рендеринг SwiftUI View -> UIImage (1080x1920), без обращения к сети.
//

import SwiftUI

enum StoryRenderer {
    /// Фиксированный размер карточки под формат Instagram Stories (9:16)
    static let storySize = CGSize(width: 1080, height: 1920)

    /// Рендерит переданный View в растровое изображение точного размера storySize.
    /// iOS 16+. Полностью офлайн — не требует сети и не обращается к диску.
    @MainActor
    static func renderStoryImage<Content: View>(@ViewBuilder view: () -> Content) -> UIImage? {
        let content = view()
            .frame(width: storySize.width, height: storySize.height)

        let renderer = ImageRenderer(content: content)

        // scale = 1, т.к. мы уже задаём абсолютный пиксельный размер во frame.
        // Если оставить scale по умолчанию (равный @2x/@3x экрана), итоговое
        // изображение получится крупнее заданных 1080x1920 — так что фиксируем явно.
        renderer.scale = 1.0
        renderer.isOpaque = true

        return renderer.uiImage
    }
}
