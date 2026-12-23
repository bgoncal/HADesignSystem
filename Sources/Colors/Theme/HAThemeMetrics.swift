import Foundation

/// What a theme sets that is not a colour, for one mode: the lengths (a radius, a border width),
/// the shadows and the backdrop filters its variables resolve to, by name without the leading `--`.
/// A variable the theme leaves alone, or sets to something that is none of these, is not in it,
/// and whoever draws keeps the design system's own value.
public struct HAThemeMetrics: Equatable, Hashable, Sendable {
    /// In points.
    public let lengths: [String: Double]
    /// An empty list is the theme saying `none`.
    public let shadows: [String: [HAThemeShadow]]
    /// ``HABackdropFilter/none`` is the theme saying `none`.
    public let filters: [String: HABackdropFilter]

    public init(
        lengths: [String: Double] = [:],
        shadows: [String: [HAThemeShadow]] = [:],
        filters: [String: HABackdropFilter] = [:]
    ) {
        self.lengths = lengths
        self.shadows = shadows
        self.filters = filters
    }

    public static let none = HAThemeMetrics()
}
