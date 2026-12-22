import Foundation

/// What a theme sets that is not a colour, for one mode: the lengths (a radius, a border width)
/// and the shadows its variables resolve to, by name without the leading `--`. A variable the
/// theme leaves alone, or sets to something that is not a length or a shadow, is not in it, and
/// whoever draws keeps the design system's own value.
public struct HAThemeMetrics: Equatable, Hashable, Sendable {
    /// In points.
    public let lengths: [String: Double]
    /// An empty list is the theme saying `none`.
    public let shadows: [String: [HAThemeShadow]]

    public init(lengths: [String: Double] = [:], shadows: [String: [HAThemeShadow]] = [:]) {
        self.lengths = lengths
        self.shadows = shadows
    }

    public static let none = HAThemeMetrics()
}
