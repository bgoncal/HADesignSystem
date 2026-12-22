#if os(iOS)
@testable import HADesignSystemKit
import SwiftUI
import Testing

/// What a card's surface is under a theme: the variables the frontend's `ha-card` reads, and the
/// design system's own values for whichever the theme leaves alone.
struct HACardSurfaceTests {
    private static let glow = HAThemeShadow(
        x: 0,
        y: 4,
        blur: 12,
        color: HAThemeRGBA(red: 0, green: 0, blue: 0, alpha: 0.2)
    )
    private static let highlight = HAThemeShadow(
        x: 0,
        y: 1,
        color: HAThemeRGBA(red: 255, green: 255, blue: 255, alpha: 0.3),
        isInset: true
    )

    private static func palette(
        lengths: [String: Double] = [:],
        shadows: [String: [HAThemeShadow]] = [:],
        darkLengths: [String: Double] = [:]
    ) -> HAThemePalette {
        HAThemePalette(
            id: "test",
            light: [:],
            dark: [:],
            lightMetrics: HAThemeMetrics(lengths: lengths, shadows: shadows),
            darkMetrics: HAThemeMetrics(lengths: darkLengths)
        )
    }

    /// No theme, and a theme that sets nothing for a card, both leave the card as the design
    /// system draws it: a 12pt radius, a 1pt border and no shadow of the theme's. Its colours then
    /// are the card background and the divider, which the gallery's recorded pictures hold.
    @Test(arguments: [nil, HAThemePalette(id: "plain", light: [:], dark: [:])])
    func withoutAThemeTheCardIsTheDesignSystemsOwn(palette: HAThemePalette?) {
        for isDark in [false, true] {
            let surface = HACardSurface(palette: palette, isDark: isDark)

            #expect(surface.cornerRadius == DesignSystem.CornerRadius.oneAndHalf)
            #expect(surface.borderWidth == DesignSystem.Border.Width.default)
            #expect(surface.shadows == nil)
            #expect(surface.outerShadows.isEmpty)
            #expect(surface.insetShadows.isEmpty)
        }
    }

    @Test func theThemeSetsTheRadiusTheBorderAndTheShadows() {
        let surface = HACardSurface(
            palette: Self.palette(
                lengths: ["ha-card-border-radius": 18, "ha-card-border-width": 0.5],
                shadows: ["ha-card-box-shadow": [Self.highlight, Self.glow]]
            ),
            isDark: false
        )

        #expect(surface.cornerRadius == 18)
        #expect(surface.borderWidth == 0.5)
        #expect(surface.shadows == [Self.highlight, Self.glow])
        #expect(surface.outerShadows == [Self.glow])
        #expect(surface.insetShadows == [Self.highlight])
    }

    /// Metro's cards: square, without a border, and `box-shadow: none`, which is not the same as
    /// saying nothing: a raised card then has no shadow either.
    @Test func zeroAndNoneAreValuesOfTheirOwn() {
        let surface = HACardSurface(
            palette: Self.palette(
                lengths: ["ha-card-border-radius": 0, "ha-card-border-width": 0],
                shadows: ["ha-card-box-shadow": []]
            ),
            isDark: false
        )

        #expect(surface.cornerRadius == 0)
        #expect(surface.borderWidth == 0)
        #expect(surface.shadows == [])
    }

    @Test func aNegativeLengthIsNotOne() {
        let surface = HACardSurface(
            palette: Self.palette(lengths: ["ha-card-border-radius": -4, "ha-card-border-width": -1]),
            isDark: false
        )

        #expect(surface.cornerRadius == DesignSystem.CornerRadius.oneAndHalf)
        #expect(surface.borderWidth == DesignSystem.Border.Width.default)
    }

    /// Each mode has its own lengths: what the theme resolves to in dark is not filled in from light.
    @Test func eachModeHasItsOwnLengths() {
        let palette = Self.palette(lengths: ["ha-card-border-radius": 18], darkLengths: ["ha-card-border-width": 2])

        #expect(HACardSurface(palette: palette, isDark: false).cornerRadius == 18)
        #expect(HACardSurface(palette: palette, isDark: true).cornerRadius == DesignSystem.CornerRadius.oneAndHalf)
        #expect(HACardSurface(palette: palette, isDark: true).borderWidth == 2)
    }

    @Test func theThemeSetsTheBackgroundAndTheBorderColour() {
        let fill = HAThemeRGBA(red: 245, green: 245, blue: 245, alpha: 0.4)
        let line = HAThemeRGBA(red: 255, green: 255, blue: 255, alpha: 0.3)
        let palette = HAThemePalette(
            id: "glass",
            light: ["ha-card-background": fill, "ha-card-border-color": line],
            dark: [:]
        )
        let surface = HACardSurface(palette: palette, isDark: false)

        #expect(surface.background == Color(fill))
        #expect(surface.border == Color(line))
    }

    /// Around the card a shadow is the card grown by its spread and moved by its offset; a spread
    /// that shrinks it to nothing leaves nothing to draw.
    @Test func aShadowAroundTheCardIsTheCardGrownAndMoved() {
        let card = CGRect(x: 20, y: 20, width: 100, height: 60)
        let shadow = HAThemeShadow(x: 2, y: 4, blur: 8, spread: 3, color: Self.glow.color)
        let path = HACardShadows.path(of: shadow, card: card, cornerRadius: 12, placement: .around)

        #expect(path.boundingRect == CGRect(x: 19, y: 21, width: 106, height: 66))

        let gone = HAThemeShadow(x: 0, y: 0, spread: -40, color: Self.glow.color)
        #expect(HACardShadows.path(of: gone, card: card, cornerRadius: 12, placement: .around).isEmpty)
    }

    /// LCARS asks for a radius of 34 on tiles 56 tall: the outline is capped at half the shorter
    /// side, as the browser caps it, and stays inside its rectangle however it is inset.
    @Test func theOutlineNeverRoundsMoreThanHalfItsShorterSide() {
        let rect = CGRect(x: 0, y: 0, width: 120, height: 56)
        let capped = HACardShape(cornerRadius: 34).path(in: rect)
        let pill = HACardShape(cornerRadius: 28).path(in: rect)

        #expect(capped.boundingRect == rect)
        #expect(capped.contains(CGPoint(x: 1, y: 28)))
        #expect(!capped.contains(CGPoint(x: 2, y: 2)))
        #expect(capped.contains(CGPoint(x: 60, y: 1)))
        #expect(capped.boundingRect == pill.boundingRect)

        let inset = HACardShape(cornerRadius: 34).inset(by: 1).path(in: rect)
        #expect(inset.boundingRect == rect.insetBy(dx: 1, dy: 1))
        #expect(HACardShape(cornerRadius: 34).inset(by: 40).path(in: rect).isEmpty)
        #expect(HACardShape(cornerRadius: -4).path(in: rect).boundingRect == rect)
    }

    /// Inside the card it is everything but the card shrunk by the spread: the centre stays clear
    /// and the band along the edge, and all that is outside, is filled.
    @Test func aShadowInsideTheCardLeavesTheShrunkCardClear() {
        let card = CGRect(x: 0, y: 0, width: 100, height: 60)
        let shadow = HAThemeShadow(x: 0, y: 0, blur: 2, spread: 5, color: Self.highlight.color, isInset: true)
        let path = HACardShadows.path(of: shadow, card: card, cornerRadius: 0, placement: .inside)

        #expect(!path.contains(CGPoint(x: 50, y: 30), eoFill: true))
        #expect(path.contains(CGPoint(x: 2, y: 30), eoFill: true))
        #expect(path.contains(CGPoint(x: -10, y: 30), eoFill: true))
    }
}
#endif
