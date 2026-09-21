import SwiftUI

enum StoryRenderer {
    static let storySize = CGSize(width: 1080, height: 1920)
    @MainActor
    static func renderStoryImage<Content: View>(@ViewBuilder view: () -> Content) -> UIImage? {
        let content = view()
            .frame(width: storySize.width, height: storySize.height)

        let renderer = ImageRenderer(content: content)
        renderer.scale = 1.0
        renderer.isOpaque = true

        return renderer.uiImage
    }
}
