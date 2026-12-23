#if !os(watchOS)
import SwiftUI

public extension View {
    /// Draws the text under it that has no colour or font of its own in the theme's. For a
    /// surface that is itself drawn in the theme: a card, a badge, a page over the theme's
    /// background. ``HACard`` does it for what it holds.
    ///
    /// It changes nothing when the theme leaves the frontend's text colours alone, or without one.
    func haThemedText() -> some View {
        modifier(HAThemedTextModifier())
    }

    /// The way back to the system's text colours and font, for what a themed surface presents over itself on
    /// the system's own background: a sheet inherits those of the view it is presented from. It
    /// changes nothing where the text is not themed.
    func haSystemText() -> some View {
        modifier(HASystemTextModifier())
            .haSystemFont()
    }

    /// Draws a text or a glyph as the frontend's primary or secondary text: in the theme's colour
    /// for it on a surface that has ``haThemedText()``, in the system's label colours anywhere else.
    ///
    /// - Parameter color: a colour of its own, which goes before both.
    func haTextStyle(_ role: HATextRole, unless color: Color? = nil) -> some View {
        modifier(HATextStyleModifier(role: role, color: color, isHierarchical: false))
    }

    /// Draws a text or a glyph as secondary text, which without a theme is the fainter form of
    /// whatever is around it (SwiftUI's `.secondary`) rather than a colour of its own.
    func haSecondaryText() -> some View {
        modifier(HATextStyleModifier(role: .secondary, color: nil, isHierarchical: true))
    }

    /// Draws a button, or a menu, whose label is a row of a list rather than an action's name, in the
    /// colour of primary text.
    func haTextTint(opacity: Double = 1) -> some View {
        modifier(HATextTintModifier(opacity: opacity))
    }
}

/// Puts the theme's text colours under it, as the foreground style and in the environment for
/// ``SwiftUICore/View/haTextStyle(_:)``.
private struct HAThemedTextModifier: ViewModifier {
    @Environment(\.haThemePalette) private var palette
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        // The theme of this part of the screen, else the app's: the one the surface reads too.
        let theme = palette ?? HAThemeStore.current
        if let primary = HATextRole.primary.color(in: theme, isDark: colorScheme == .dark) {
            content
                .foregroundStyle(primary)
                .haThemedFont()
                .buttonStyle(HAThemedButtonStyle())
                .environment(\.haThemedTextPalette, theme)
        } else {
            // A part of the page with a theme of its own, which has nothing to say about text, or
            // no theme at all.
            content
                .modifier(HASystemTextModifier())
                .haThemedFont()
        }
    }
}

private struct HASystemTextModifier: ViewModifier {
    @Environment(\.haThemedTextPalette) private var surrounding

    func body(content: Content) -> some View {
        if surrounding != nil {
            content
                .foregroundStyle(Color(uiColor: .label))
                .buttonStyle(HAThemedButtonStyle())
                .environment(\.haThemedTextPalette, nil)
        } else {
            content
        }
    }
}

private struct HATextTintModifier: ViewModifier {
    @Environment(\.haTextColors) private var colors
    let opacity: Double

    func body(content: Content) -> some View {
        content.tint(opacity == 1 ? colors.primary : colors.primary.opacity(opacity))
    }
}

private struct HATextStyleModifier: ViewModifier {
    @Environment(\.haThemedTextPalette) private var palette
    @Environment(\.colorScheme) private var colorScheme
    let role: HATextRole
    let color: Color?
    let isHierarchical: Bool

    func body(content: Content) -> some View {
        content.foregroundStyle(style)
    }

    private var style: AnyShapeStyle {
        if let color = color ?? role.color(in: palette, isDark: colorScheme == .dark) {
            return AnyShapeStyle(color)
        }
        if isHierarchical {
            return AnyShapeStyle(HierarchicalShapeStyle.secondary)
        }
        return AnyShapeStyle(role.systemColor)
    }
}
#endif
