#if !os(watchOS)
import SwiftUI

public extension View {
    /// Draws the title and subtitle the system's navigation bar shows for this page in the theme's
    /// primary text colour, for a page drawn over the theme's background. The bar itself and its
    /// buttons stay the system's. Without a text colour in the theme the title is the system's too.
    func haThemedNavigationTitle() -> some View {
        modifier(HAThemedNavigationTitleModifier())
    }
}

private struct HAThemedNavigationTitleModifier: ViewModifier {
    @Environment(\.haThemePalette) private var palette
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        let color = HATextRole.primary.color(
            in: palette ?? HAThemeStore.current,
            isDark: colorScheme == .dark
        )
        content.background(HAThemedNavigationTitle(color: color.map { UIColor($0) }))
    }
}
#endif
