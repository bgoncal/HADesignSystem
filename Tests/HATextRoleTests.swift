@testable import HADesignSystemKit
import SwiftUI
import Testing

/// Which of a theme's colours text is drawn in, and when it is left to the system.
struct HATextRoleTests {
    private static let amber = HAThemeRGBA(red: 255, green: 153, blue: 0)
    private static let violet = HAThemeRGBA(red: 153, green: 102, blue: 204)

    private static func palette(own: Set<String>, colors: [String: HAThemeRGBA]) -> HAThemePalette {
        HAThemePalette(id: "text", light: colors, dark: colors, lightOwn: own, darkOwn: [])
    }

    private static let both = palette(
        own: ["primary-text-color", "secondary-text-color"],
        colors: ["primary-text-color": amber, "secondary-text-color": violet]
    )

    @Test func aThemesTextColoursAreUsed() {
        #expect(HATextRole.primary.color(in: Self.both, isDark: false) == Color(Self.amber))
        #expect(HATextRole.secondary.color(in: Self.both, isDark: false) == Color(Self.violet))
        #expect(HATextRole.tertiary.color(in: Self.both, isDark: false) == Color(Self.violet).opacity(0.6))
    }

    /// The palette of the default theme has text colours too, the frontend's: those are not the
    /// theme's doing, and the text stays the system's.
    @Test(arguments: HATextRole.allCases)
    func theFrontendsOwnColoursAreLeftToTheSystem(role: HATextRole) {
        #expect(role.color(in: Self.both, isDark: true) == nil)
        #expect(role.color(in: Self.palette(own: [], colors: Self.both.light), isDark: false) == nil)
        #expect(role.color(in: nil, isDark: false) == nil)
    }

    @Test func aThemeWithOnlyAPrimaryColourFadesItForTheRest() {
        let palette = Self.palette(own: ["primary-text-color"], colors: Self.both.light)
        #expect(HATextRole.secondary.color(in: palette, isDark: false) == Color(Self.amber).opacity(0.65))
        #expect(HATextRole.tertiary.color(in: palette, isDark: false) == Color(Self.amber).opacity(0.65).opacity(0.6))
    }

    @Test func aThemeWithOnlyASecondaryColourLeavesThePrimary() {
        let palette = Self.palette(own: ["secondary-text-color"], colors: Self.both.light)
        #expect(HATextRole.primary.color(in: palette, isDark: false) == nil)
        #expect(HATextRole.secondary.color(in: palette, isDark: false) == Color(Self.violet))
    }

    /// A light theme with white text has a dark page: a pressed toggle, filled with the text's
    /// colour, needs the page's for its glyph, not the system's white.
    @Test func whatIsDrawnOnTheTextColourTakesTheThemesPage() {
        let colors = ["primary-text-color": Self.amber, "primary-background-color": Self.violet]
        let own = Self.palette(own: ["primary-text-color"], colors: colors)
        #expect(HATextColors(palette: own, isDark: false).onPrimary == Color(Self.violet))
    }

    @Test func whatIsDrawnOnTheSystemsTextColourStaysTheSystems() {
        let system = Color(uiColor: .systemBackground)
        let colors = ["primary-text-color": Self.amber, "primary-background-color": Self.violet]
        #expect(HATextColors(palette: nil, isDark: false).onPrimary == system)
        #expect(HATextColors(palette: Self.palette(own: [], colors: colors), isDark: false).onPrimary == system)
        #expect(HATextColors(palette: Self.both, isDark: false).onPrimary == system)
    }
}
