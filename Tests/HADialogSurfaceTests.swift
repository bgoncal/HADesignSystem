@testable import HADesignSystemKit
import Testing

@Suite("Dialog surface")
struct HADialogSurfaceTests {
    private static let red = HAThemeRGBA(red: 255, green: 0, blue: 0)
    private static let glass = HAThemeRGBA(red: 254, green: 244, blue: 242, alpha: 0.35)

    private func surface(
        _ colors: [String: HAThemeRGBA],
        own: Set<String>? = nil,
        lengths: [String: Double] = [:],
        filters: [String: HABackdropFilter] = [:]
    ) -> HADialogSurface {
        HADialogSurface(
            palette: HAThemePalette(
                id: "test",
                light: colors,
                dark: [:],
                lightMetrics: HAThemeMetrics(lengths: lengths, shadows: [:], filters: filters),
                lightOwn: own ?? Set(colors.keys)
            ),
            isDark: false
        )
    }

    @Test("Without a theme a dialog is the card's colour in the system's sheet")
    func noTheme() {
        let surface = HADialogSurface(palette: nil, isDark: false)
        #expect(surface.color == nil)
        #expect(surface.cornerRadius == nil)
        #expect(surface.blur == .none)
        #expect(!surface.isSeeThrough)
    }

    @Test("A colour the theme did not set is not taken for its choice")
    func frontendsOwnColour() {
        #expect(surface(["ha-dialog-surface-background": Self.red], own: []).color == nil)
    }

    @Test("The sheet's own variables come before the dialog's")
    func order() {
        let both = surface(
            ["ha-bottom-sheet-surface-background": Self.glass, "ha-dialog-surface-background": Self.red],
            lengths: ["ha-bottom-sheet-border-radius": 8, "ha-dialog-border-radius": 0]
        )
        #expect(both.color == Self.glass)
        #expect(both.cornerRadius == 8)
        let dialog = surface(["ha-dialog-surface-background": Self.red], lengths: ["ha-dialog-border-radius": 0])
        #expect(dialog.color == Self.red)
        #expect(dialog.cornerRadius == 0)
        #expect(!dialog.isSeeThrough)
    }

    @Test("Without variables of its own a dialog has the scale's radius")
    func scale() {
        #expect(surface([:], lengths: ["ha-border-radius-2xl": 28]).cornerRadius == 28)
        #expect(surface([:], lengths: ["ha-border-radius-2xl": 28, "ha-dialog-border-radius": 4]).cornerRadius == 4)
    }

    @Test("A theme with see-through cards and no colour for dialogs has see-through dialogs")
    func cardsColour() {
        let cards = surface(["card-background-color": Self.glass])
        #expect(cards.color == Self.glass)
        #expect(cards.isSeeThrough)
        #expect(cards.blur == .none)
        #expect(!surface(["card-background-color": Self.red]).isSeeThrough)
        let both = surface(["card-background-color": Self.glass, "ha-dialog-surface-background": Self.red])
        #expect(both.color == Self.red)
    }

    @Test("The nearest material stands in for the filter", arguments: [
        (0.0, HADialogSurface.Blur.none), (4, .thin), (18, .regular), (40, .thick),
    ])
    func blur(radius: Double, blur: HADialogSurface.Blur) {
        let surface = surface(
            ["ha-dialog-surface-background": Self.glass],
            filters: ["ha-dialog-surface-backdrop-filter": HABackdropFilter([.blur(radius), .saturate(1.2)])]
        )
        #expect(surface.isSeeThrough)
        #expect(surface.blur == blur)
    }
}
