import Foundation

/// One shadow of a theme's `box-shadow`, in points: where it falls, how far it blurs and spreads,
/// its colour, and whether it is drawn inside the surface instead of around it.
public struct HAThemeShadow: Equatable, Hashable, Sendable {
    public let x: Double
    public let y: Double
    public let blur: Double
    public let spread: Double
    public let color: HAThemeRGBA
    public let isInset: Bool

    public init(
        x: Double,
        y: Double,
        blur: Double = 0,
        spread: Double = 0,
        color: HAThemeRGBA,
        isInset: Bool = false
    ) {
        self.x = x
        self.y = y
        self.blur = blur
        self.spread = spread
        self.color = color
        self.isInset = isInset
    }
}
