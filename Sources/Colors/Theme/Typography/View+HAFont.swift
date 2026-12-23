import SwiftUI

public extension View {
    /// Draws the text under it in a font of the design system, with the theme's family, size and
    /// weight for it where the theme has them. For text: a symbol takes SwiftUI's `font(_:)`, for
    /// the frontend's icons do not follow its fonts either.
    func haFont(_ font: HAFont) -> some View {
        modifier(HAFontModifier(haFont: font))
    }

    /// Gives the text under it that names no font the theme's, where the system would draw it in
    /// its body font: ``haThemedText()`` does. It changes nothing without a theme that has one.
    func haThemedFont() -> some View {
        modifier(HAThemedFontModifier())
    }
}

private struct HAFontModifier: ViewModifier {
    @Environment(\.haFonts) private var fonts
    let haFont: HAFont

    func body(content: Content) -> some View {
        content.font(fonts.font(haFont))
    }
}

private struct HAThemedFontModifier: ViewModifier {
    @Environment(\.haFonts) private var fonts

    func body(content: Content) -> some View {
        content.transformEnvironment(\.font) { font in
            if fonts.isThemed, font == nil {
                font = fonts.font(.body)
            }
        }
    }
}
