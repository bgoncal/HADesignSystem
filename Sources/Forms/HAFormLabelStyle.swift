#if !os(watchOS)
import SwiftUI

/// What a form draws its labels, helper texts and glyphs in: the frontend's
/// `--ha-color-on-neutral-quiet`, or in a theme with a secondary text colour of its own, on a surface
/// drawn in the theme, that colour.
///
/// Few themes set the frontend's newer `--ha-color-…` variables. The grey of those is made for the
/// frontend's own light and dark cards, and can all but disappear on a theme's.
struct HAFormLabelStyle: ShapeStyle {
    /// Whether the field is being typed in or the option is picked, which is drawn in the primary colour.
    var isActive = false

    func resolve(in environment: EnvironmentValues) -> Color {
        if isActive {
            return .haPrimary
        }
        let palette = environment.haThemedTextPalette
        let isDark = environment.colorScheme == .dark
        guard palette?.ownColor("ha-color-on-neutral-quiet", isDark: isDark) == nil else {
            return .haOnNeutralQuiet
        }
        return HATextRole.secondary.color(in: palette, isDark: isDark) ?? .haOnNeutralQuiet
    }
}
#endif
