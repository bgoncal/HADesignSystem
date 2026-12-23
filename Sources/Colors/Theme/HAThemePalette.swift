import Foundation

/// A theme as the design system draws it: what each of the frontend's colour variables resolves
/// to in it, in light mode and in dark mode, by name without the leading `--`, and the lengths and
/// shadows it sets for the surfaces that read them (a card's radius, border and shadow). Whoever
/// knows the server's themes resolves them (the dashboard runtime's theme engine does) and hands
/// the result here.
///
/// It is carried down the view tree in the environment, and to UIKit as a trait, so that every
/// themed colour resolves through the palette of the part of the screen it is drawn in: the
/// app's theme, or a view's or card's own.
public struct HAThemePalette: Equatable, Hashable, Sendable {
    /// What tells two palettes apart without comparing every colour: the theme's name and the
    /// choices it was resolved with.
    public let id: String
    public let light: [String: HAThemeRGBA]
    public let dark: [String: HAThemeRGBA]
    public let lightMetrics: HAThemeMetrics
    public let darkMetrics: HAThemeMetrics
    /// The variables whose colour in light mode is the theme's doing: not the frontend's own.
    public let lightOwn: Set<String>
    /// The variables whose colour in dark mode is the theme's doing: not the frontend's own.
    public let darkOwn: Set<String>

    public init(
        id: String,
        light: [String: HAThemeRGBA],
        dark: [String: HAThemeRGBA],
        lightMetrics: HAThemeMetrics = .none,
        darkMetrics: HAThemeMetrics = .none,
        lightOwn: Set<String> = [],
        darkOwn: Set<String> = []
    ) {
        self.id = id
        self.light = light
        self.dark = dark
        self.lightMetrics = lightMetrics
        self.darkMetrics = darkMetrics
        self.lightOwn = lightOwn
        self.darkOwn = darkOwn
    }

    /// A variable's colour in a mode, `nil` when the palette does not have it.
    public func color(_ variable: String, isDark: Bool) -> HAThemeRGBA? {
        let name = Self.name(of: variable)
        return isDark ? dark[name] ?? light[name] : light[name]
    }

    /// A variable's colour in a mode when the theme is what decided it, `nil` when it is the
    /// frontend's own: for what the design system draws in the system's colours unless a theme has
    /// one, such as text.
    public func ownColor(_ variable: String, isDark: Bool) -> HAThemeRGBA? {
        guard (isDark ? darkOwn : lightOwn).contains(Self.name(of: variable)) else {
            return nil
        }
        return color(variable, isDark: isDark)
    }

    /// A variable's length in a mode, in points; `nil` when the theme does not set one.
    ///
    /// Unlike a colour, a mode's lengths and shadows are whole: whoever resolves the theme has
    /// already laid its dark mode over what it sets for both, so dark does not borrow from light.
    public func length(_ variable: String, isDark: Bool) -> Double? {
        (isDark ? darkMetrics : lightMetrics).lengths[Self.name(of: variable)]
    }

    /// A `box-shadow` variable's shadows in a mode: empty when the theme says `none`, `nil` when
    /// it does not set one.
    public func shadows(_ variable: String, isDark: Bool) -> [HAThemeShadow]? {
        (isDark ? darkMetrics : lightMetrics).shadows[Self.name(of: variable)]
    }

    /// A `backdrop-filter` variable's filter in a mode: ``HABackdropFilter/none`` when the theme
    /// says `none`, `nil` when it does not set one.
    public func filter(_ variable: String, isDark: Bool) -> HABackdropFilter? {
        (isDark ? darkMetrics : lightMetrics).filters[Self.name(of: variable)]
    }

    /// What the theme does to text in a mode other than colour it, `nil` when nothing.
    func typography(isDark: Bool) -> HAThemeTypography? {
        (isDark ? darkMetrics : lightMetrics).typography
    }

    /// The same theme with one mode's values in both, for a part of the screen that is drawn in the
    /// other mode than the app is in and still has to be the theme's as the app shows it.
    func fixed(toDark isDark: Bool) -> HAThemePalette {
        let colors = isDark ? light.merging(dark) { _, dark in dark } : light
        let metrics = isDark ? darkMetrics : lightMetrics
        let own = isDark ? darkOwn : lightOwn
        return HAThemePalette(
            id: "\(id)|\(isDark ? "dark" : "light")",
            light: colors,
            dark: colors,
            lightMetrics: metrics,
            darkMetrics: metrics,
            lightOwn: own,
            darkOwn: own
        )
    }

    private static func name(of variable: String) -> String {
        variable.hasPrefix("--") ? String(variable.dropFirst(2)) : variable
    }

    public static func == (lhs: HAThemePalette, rhs: HAThemePalette) -> Bool {
        lhs.id == rhs.id
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
