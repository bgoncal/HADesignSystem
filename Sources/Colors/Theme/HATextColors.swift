import SwiftUI

/// The colours of text where a view is drawn: the theme's on a surface drawn in the theme, the
/// system's anywhere else. For what needs a `Color` and not a style: a part of a longer `Text`,
/// a drawing, one of several colours.
public struct HATextColors {
    let palette: HAThemePalette?
    let isDark: Bool

    public var primary: Color {
        color(.primary)
    }

    public var secondary: Color {
        color(.secondary)
    }

    /// What is drawn on a shape filled with the primary text colour, such as the glyph of a pressed
    /// toggle: the theme's page colour where the theme has a text colour of its own, for the two are
    /// made to be read on one another, and the system's background anywhere else.
    public var onPrimary: Color {
        guard HATextRole.primary.color(in: palette, isDark: isDark) != nil,
              let page = palette?.color("primary-background-color", isDark: isDark) else {
            #if os(watchOS)
            return .black
            #else
            return Color(uiColor: .systemBackground)
            #endif
        }
        return Color(page)
    }

    public func color(_ role: HATextRole) -> Color {
        role.color(in: palette, isDark: isDark) ?? role.systemColor
    }
}

public extension EnvironmentValues {
    /// The colours of text here. See ``SwiftUICore/View/haThemedText()``.
    var haTextColors: HATextColors {
        HATextColors(palette: haThemedTextPalette, isDark: colorScheme == .dark)
    }
}
