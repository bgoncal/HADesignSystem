#if !os(watchOS)
import SwiftUI

/// One picture or gradient behind a page, and how it is laid out in it.
public struct HAPageBackgroundLayer: Equatable {
    public enum Content: Equatable {
        /// - Parameter size: The picture's own size, in points.
        case image(Image, size: CGSize)
        case gradient(HAPageBackgroundGradient)
    }

    /// The CSS `background-size` it has.
    public enum Size: CaseIterable, Sendable {
        /// The picture's own size. A gradient has none and fills the page.
        case auto
        /// As large as it takes to leave nothing of the page uncovered.
        case cover
        /// As large as it can be with all of it showing.
        case contain
        /// The page's size, whatever that does to its proportions.
        case stretch
    }

    public var content: Content
    public var size: Size
    /// The CSS `background-position`: which point of the picture is on the same point of the page.
    public var position: UnitPoint
    public var repeats: Bool

    public init(content: Content, size: Size = .cover, position: UnitPoint = .center, repeats: Bool = false) {
        self.content = content
        self.size = size
        self.position = position
        self.repeats = repeats
    }

    /// Where a picture of this size goes in a page.
    static func frame(of picture: CGSize, in page: CGSize, size: Size, position: UnitPoint) -> CGRect {
        guard picture.width > 0, picture.height > 0 else {
            return .zero
        }
        let horizontal = page.width / picture.width
        let vertical = page.height / picture.height
        let drawn: CGSize
        switch size {
        case .auto:
            drawn = picture
        case .cover:
            let scale = max(horizontal, vertical)
            drawn = CGSize(width: picture.width * scale, height: picture.height * scale)
        case .contain:
            let scale = min(horizontal, vertical)
            drawn = CGSize(width: picture.width * scale, height: picture.height * scale)
        case .stretch:
            drawn = page
        }
        return CGRect(
            x: (page.width - drawn.width) * position.x,
            y: (page.height - drawn.height) * position.y,
            width: drawn.width,
            height: drawn.height
        )
    }
}
#endif
