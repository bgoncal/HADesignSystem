#if os(iOS)
@testable import HADesignSystemKit
import SwiftUI
import Testing

/// The corner radii under a theme that sets the frontend's radius scale.
struct HARadiiTests {
    private static func radii(_ lengths: [String: Double]) -> HARadii {
        let metrics = HAThemeMetrics(lengths: lengths)
        return HARadii(
            palette: HAThemePalette(id: "test", light: [:], dark: [:], lightMetrics: metrics, darkMetrics: .none),
            isDark: false
        )
    }

    @Test func withoutAThemeARadiusIsItself() {
        let radii = HARadii(palette: nil, isDark: false)

        #expect(radii(8) == 8)
        #expect(radii(10) == 10)
        #expect(radii.card == 12)
        #expect(radii.pill("ha-badge-border-radius") == nil)
    }

    @Test(arguments: HARadiusToken.allCases)
    func aRadiusOfTheScaleIsTheThemes(token: HARadiusToken) {
        let radii = Self.radii([token.rawValue: 7])

        #expect(radii(CGFloat(token.defaultRadius)) == 7)
        #expect(radii(10) == 10)
    }

    /// The design system's constants are the frontend's scale, which is how a radius says its token.
    @Test func theDesignSystemsRadiiAreTheScales() {
        #expect(HARadiusToken(radius: DesignSystem.CornerRadius.half) == .small)
        #expect(HARadiusToken(radius: DesignSystem.CornerRadius.one) == .medium)
        #expect(HARadiusToken(radius: DesignSystem.CornerRadius.oneAndHalf) == .large)
        #expect(HARadiusToken(radius: DesignSystem.CornerRadius.two) == .extraLarge)
        #expect(HARadiusToken(radius: DesignSystem.StateControl.cornerRadius) == .extraLarge6)
    }

    @Test func aComponentsOwnVariableGoesBeforeTheScale() {
        let radii = Self.radii(["ha-border-radius-lg": 18, "ha-card-border-radius": 5, "ha-border-radius-xl": 22])

        #expect(radii.card == 5)
        #expect(radii(12) == 18)
        #expect(radii(16, for: "ha-section-border-radius") == 22)
        #expect(Self.radii(["ha-border-radius-lg": 18]).card == 18)
        #expect(Self.radii(["ha-section-border-radius": 3])(16, for: "ha-section-border-radius") == 3)
        #expect(Self.radii(["ha-border-radius-lg": -1]).card == 12)
    }

    @Test func aPillKeepsItsEndsUnlessTheRadiusIsShorter() {
        let rect = CGRect(x: 0, y: 0, width: 100, height: 40)
        let pill = Capsule().path(in: rect)

        #expect(HAPillShape(radius: nil).path(in: rect) == pill)
        #expect(HAPillShape(radius: 9999).path(in: rect) == pill)
        let square = CGRect(x: 0, y: 0, width: 36, height: 36)
        #expect(HAPillShape(radius: nil, isCircle: true).path(in: square) == Circle().path(in: square))
        #expect(HAPillShape(radius: 4).path(in: rect) == RoundedRectangle(cornerRadius: 4).path(in: rect))
        #expect(Self.radii(["ha-border-radius-pill": 4]).pill("ha-badge-border-radius") == 4)
        let own = Self.radii(["ha-border-radius-pill": 4, "ha-badge-border-radius": 6])
        #expect(own.pill("ha-badge-border-radius") == 6)
    }
}
#endif
