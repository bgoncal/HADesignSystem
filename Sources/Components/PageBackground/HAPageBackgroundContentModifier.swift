#if !os(watchOS)
import SwiftUI

/// See ``SwiftUICore/View/haPageBackgroundContent()``.
struct HAPageBackgroundContentModifier: ViewModifier {
    @Environment(\.haPageScrollingBackground) private var scrolling

    func body(content: Content) -> some View {
        content
            .background {
                if let scrolling {
                    HAPageScrollingBackgroundView(scrolling: scrolling)
                }
            }
            .background {
                GeometryReader { proxy in
                    Color.clear
                        .preference(key: HAPageContentHeightKey.self, value: proxy.size.height)
                }
            }
            .coordinateSpace(name: HAPageBackdrop.contentSpace)
    }
}

public extension View {
    /// Marks what scrolls on a page with a background, so that a background that is not
    /// ``HAPageBackground/isFixed`` scrolls with it. It goes on all of the content inside the
    /// `ScrollView`, as wide as the page; ``haPageBackground(_:)`` goes outside.
    func haPageBackgroundContent() -> some View {
        modifier(HAPageBackgroundContentModifier())
    }
}
#endif
