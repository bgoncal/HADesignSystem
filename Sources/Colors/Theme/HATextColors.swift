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
