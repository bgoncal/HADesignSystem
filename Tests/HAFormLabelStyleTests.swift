@testable import HADesignSystemKit
import SwiftUI
import Testing

/// What a form's labels are drawn in, on a surface drawn in a theme and off one.
struct HAFormLabelStyleTests {
    private static let violet = HAThemeRGBA(red: 153, green: 102, blue: 204)

    private static func environment(own: Set<String>, isSurfaceThemed: Bool = true) -> EnvironmentValues {
        let colors = ["secondary-text-color": violet, "ha-color-on-neutral-quiet": violet]
        var environment = EnvironmentValues()
        environment.colorScheme = .light
        environment.haThemedTextPalette = isSurfaceThemed
            ? HAThemePalette(id: "label", light: colors, dark: colors, lightOwn: own, darkOwn: []) : nil
        return environment
    }

    private static func label(in environment: EnvironmentValues, isActive: Bool = false) -> UIColor {
        shown(HAFormLabelStyle(isActive: isActive).resolve(in: environment))
    }

    /// The frontend's colours are made anew each time and only compare equal once resolved.
    private static func shown(_ color: Color) -> UIColor {
        UIColor(color).resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
    }

    @Test func aThemesSecondaryTextIsUsedOnItsSurface() {
        let environment = Self.environment(own: ["secondary-text-color"])
        #expect(Self.label(in: environment) == Self.shown(Color(Self.violet)))
        #expect(Self.label(in: environment, isActive: true) == Self.shown(.haPrimary))
    }

    @Test func aThemeWithTheFrontendsOwnVariableKeepsIt() {
        let environment = Self.environment(own: ["secondary-text-color", "ha-color-on-neutral-quiet"])
        #expect(Self.label(in: environment) == Self.shown(.haOnNeutralQuiet))
    }

    @Test func withoutAThemeOrOffItsSurfaceItIsTheFrontends() {
        #expect(Self.label(in: Self.environment(own: [])) == Self.shown(.haOnNeutralQuiet))
        let system = Self.environment(own: ["secondary-text-color"], isSurfaceThemed: false)
        #expect(Self.label(in: system) == Self.shown(.haOnNeutralQuiet))
    }
}
