import Foundation

/// What a theme sets that is not a colour, for one mode: the lengths (a radius, a border width),
/// the shadows, the backdrop filters, the plain numbers (a font's weight, the font size scale) and
/// the font families its variables resolve to, by name without the leading `--`.
/// A variable the theme leaves alone, or sets to something that is none of these, is not in it,
/// and whoever draws keeps the design system's own value.
public struct HAThemeMetrics: Equatable, Hashable, Sendable {
    /// In points.
    public let lengths: [String: Double]
    /// An empty list is the theme saying `none`.
    public let shadows: [String: [HAThemeShadow]]
    /// ``HABackdropFilter/none`` is the theme saying `none`.
    public let filters: [String: HABackdropFilter]
    /// A weight said with a word is its number: `normal` is 400, `bold` 700.
    public let numbers: [String: Double]
    /// Each list in its order, without quotes.
    public let fontFamilies: [String: [String]]
    /// What the numbers, sizes and families come to for text. `nil` leaves it as it is.
    let typography: HAThemeTypography?

    public init(
        lengths: [String: Double] = [:],
        shadows: [String: [HAThemeShadow]] = [:],
        filters: [String: HABackdropFilter] = [:],
        numbers: [String: Double] = [:],
        fontFamilies: [String: [String]] = [:]
    ) {
        self.lengths = lengths
        self.shadows = shadows
        self.filters = filters
        self.numbers = numbers
        self.fontFamilies = fontFamilies
        self.typography = HAThemeTypography(lengths: lengths, numbers: numbers, fontFamilies: fontFamilies)
    }

    public static let none = HAThemeMetrics()
}
