#if !os(watchOS)
import SwiftUI

/// What is behind a page: a colour, and over it any number of pictures and gradients. What the
/// frontend's `hui-view-background` gets from a CSS `background`.
public struct HAPageBackground: Equatable {
    public var color: Color
    /// The one in front first, the order CSS lists them in.
    public var layers: [HAPageBackgroundLayer]
    /// How much of the layers shows over the colour, 0 to 1.
    public var opacity: Double
    /// Whether the layers stay where they are while the page scrolls over them, CSS's
    /// `background-attachment: fixed`. Those that do not are laid out over all of the page's content
    /// and scroll with it, on a page that says what that is with `haPageBackgroundContent()`.
    public var isFixed: Bool

    public init(color: Color, layers: [HAPageBackgroundLayer] = [], opacity: Double = 1, isFixed: Bool = true) {
        self.color = color
        self.layers = layers
        self.opacity = opacity
        self.isFixed = isFixed
    }

    /// The colour alone.
    var withoutLayers: HAPageBackground {
        var background = self
        background.layers = []
        return background
    }

    /// The page as it is without a background of its own: `--primary-background-color`.
    public static var plain: HAPageBackground {
        HAPageBackground(color: FrontendColors.primaryBackgroundColor.color)
    }
}
#endif
