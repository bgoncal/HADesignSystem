#if !os(watchOS)
@testable import HADesignSystemKit
import SwiftUI
import Testing

/// Which colours a system list takes from a theme: its page, its cards and its text together, or none.
struct HAInsetListColorsTests {
    private static let white = HAThemeRGBA(red: 255, green: 255, blue: 255)
    private static let black = HAThemeRGBA(red: 0, green: 0, blue: 0)
    private static let night = HAThemeRGBA(red: 32, green: 32, blue: 60)

    /// The frontend's own colours, with the theme's over them.
    private static func palette(_ own: [String: HAThemeRGBA]) -> HAThemePalette {
        let light = [
            "primary-background-color": white,
            "card-background-color": white,
            "primary-text-color": black,
            "divider-color": black,
        ].merging(own) { _, own in own }
        return HAThemePalette(id: "test", light: light, dark: light, lightOwn: Set(own.keys), darkOwn: Set(own.keys))
    }

    @Test func withoutAThemeTheListIsTheSystems() {
        #expect(HAInsetListColors(palette: nil, isDark: false) == nil)
    }

    @Test func aThemeThatSetsOtherColoursLeavesTheListToTheSystem() {
        let palette = Self.palette(["primary-color": Self.night, "divider-color": Self.night])

        #expect(HAInsetListColors(palette: palette, isDark: false) == nil)
    }

    @Test(arguments: ["primary-background-color", "card-background-color", "ha-card-background", "primary-text-color"])
    func anyOfThePageCardAndTextBringsTheOthers(variable: String) throws {
        let colors = try #require(HAInsetListColors(palette: Self.palette([variable: Self.night]), isDark: false))

        #expect(colors.page == (variable == "primary-background-color" ? Self.night : Self.white))
        #expect(colors.card == (variable.contains("card") ? Self.night : Self.white))
        #expect(colors.separator == nil)
    }

    @Test func aSeeThroughCardIsDrawnOverThePage() throws {
        let palette = Self.palette([
            "primary-background-color": Self.black,
            "ha-card-background": HAThemeRGBA(red: 255, green: 255, blue: 255, alpha: 0.2),
        ])

        let colors = try #require(HAInsetListColors(palette: palette, isDark: false))

        #expect(colors.card == HAThemeRGBA(red: 51, green: 51, blue: 51))
    }

    @Test func aClearCardGivesWayToTheColourOfOtherSurfaces() throws {
        let palette = Self.palette([
            "ha-card-background": HAThemeRGBA(red: 0, green: 0, blue: 0, alpha: 0),
            "card-background-color": Self.night,
        ])

        let colors = try #require(HAInsetListColors(palette: palette, isDark: false))

        #expect(colors.card == Self.night)
    }

    /// Light text on dark cards while the app is in light mode: the switches and arrows the system
    /// draws there are the dark mode's, in the theme's light values.
    @Test(arguments: [false, true])
    func theListIsInTheModeOfItsCards(appIsDark: Bool) throws {
        let dark = Self.palette(["card-background-color": Self.night, "primary-text-color": Self.white])
        let light = Self.palette(["card-background-color": Self.white, "primary-text-color": Self.night])

        let darkColors = try #require(HAInsetListColors(palette: dark, isDark: appIsDark))
        let lightColors = try #require(HAInsetListColors(palette: light, isDark: appIsDark))

        #expect(darkColors.isDark)
        #expect(!lightColors.isDark)
    }

    @Test func theThemeKeepsTheValuesOfTheAppsMode() throws {
        let palette = HAThemePalette(
            id: "modes",
            light: ["primary-text-color": Self.white, "primary-background-color": Self.night],
            dark: ["primary-text-color": Self.black, "accent-color": Self.black],
            lightOwn: ["primary-text-color"],
            darkOwn: ["accent-color"]
        )

        let fixed = try #require(HAInsetListColors(palette: palette, isDark: false)).palette

        for isDark in [false, true] {
            #expect(fixed.ownColor("primary-text-color", isDark: isDark) == Self.white)
            #expect(fixed.color("accent-color", isDark: isDark) == nil)
        }
        #expect(fixed != palette)
        #expect(palette.fixed(toDark: true).color("primary-background-color", isDark: false) == Self.night)
        #expect(palette.fixed(toDark: true).ownColor("accent-color", isDark: false) == Self.black)
    }

    @Test func theFillsAreTheThemesGroundsOrTheSystems() {
        var environment = EnvironmentValues()
        #expect(HAInsetListFill.page.resolve(in: environment) == Color(uiColor: .systemGroupedBackground))
        #expect(HAInsetListFill.card.resolve(in: environment) == Color(uiColor: .secondarySystemGroupedBackground))

        environment.haThemePalette = Self.palette(["card-background-color": Self.night])
        #expect(HAInsetListFill.page.resolve(in: environment) == Color(Self.white))
        #expect(HAInsetListFill.card.resolve(in: environment) == Color(Self.night))
    }
}
#endif
