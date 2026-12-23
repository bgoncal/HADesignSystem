#if !os(watchOS)
import SwiftUI

/// Gives SwiftUI's own fainter levels of text (`.secondary`, a row's value) the theme's colours for
/// them, which rows written for the system's list are drawn in.
struct HAInsetListTextLevels: ViewModifier {
    @Environment(\.haFonts) private var fonts
    let colors: HAInsetListColors?

    func body(content: Content) -> some View {
        if let palette = colors?.palette,
           let primary = HATextRole.primary.color(in: palette, isDark: false),
           let secondary = HATextRole.secondary.color(in: palette, isDark: false),
           let tertiary = HATextRole.tertiary.color(in: palette, isDark: false) {
            content
                .labeledContentStyle(HAInsetListValueStyle())
                .foregroundStyle(primary, secondary, tertiary)
        } else if fonts.isThemed {
            content
                .labeledContentStyle(HAInsetListValueStyle())
        } else {
            content
        }
    }
}
#endif
