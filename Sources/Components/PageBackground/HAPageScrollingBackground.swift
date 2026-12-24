#if !os(watchOS)
import SwiftUI

/// A page's background on its way to the content it scrolls with, and where it goes behind it.
struct HAPageScrollingBackground: Equatable {
    let background: HAPageBackground
    /// The whole page, from edge to edge, in the page's space.
    let page: CGRect
    /// What the background is laid out over: all of the content, not only what is on screen.
    let layoutSize: CGSize

    /// What a background that scrolls is laid out over: from the top edge of the page to the end of
    /// its content, and never less than the page.
    ///
    /// - Parameters:
    ///   - page: the page from edge to edge, in the page's space.
    ///   - safeSize: the page without what the bars cover.
    static func layoutSize(page: CGRect, safeSize: CGSize, contentHeight: CGFloat) -> CGSize {
        let top = max(0, -page.minY)
        let bottom = max(0, page.maxY - safeSize.height)
        return CGSize(width: page.width, height: max(page.height, top + contentHeight + bottom))
    }

    /// Where the background is in the space of the content, whatever that is scrolled to.
    var frame: CGRect {
        CGRect(origin: page.origin, size: layoutSize)
    }
}

/// How tall the content that carries the page's background is: `nil` on a page that has none.
struct HAPageContentHeightKey: PreferenceKey {
    static let defaultValue: CGFloat? = nil

    static func reduce(value: inout CGFloat?, nextValue: () -> CGFloat?) {
        value = value ?? nextValue()
    }
}

private struct HAPageScrollingBackgroundKey: EnvironmentKey {
    static let defaultValue: HAPageScrollingBackground? = nil
}

extension EnvironmentValues {
    /// The background the page's content is to draw behind itself. `nil` when the page does.
    var haPageScrollingBackground: HAPageScrollingBackground? {
        get { self[HAPageScrollingBackgroundKey.self] }
        set { self[HAPageScrollingBackgroundKey.self] = newValue }
    }
}
#endif
