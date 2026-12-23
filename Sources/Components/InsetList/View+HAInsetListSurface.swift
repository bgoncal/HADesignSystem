#if !os(watchOS)
import SwiftUI

public extension View {
    /// Draws a page that is laid out by hand on the ground of an ``HAInsetList``, with the theme's
    /// text colours when that ground is the theme's. Its cards are filled with ``HAInsetListFill/card``.
    func haInsetListPage() -> some View {
        modifier(HAInsetListPageModifier())
    }
}

private struct HAInsetListPageModifier: ViewModifier {
    @Environment(\.haThemePalette) private var palette
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        let colors = HAInsetListColors(palette: palette ?? HAThemeStore.current, isDark: colorScheme == .dark)
        content
            .haThemedFont()
            .modifier(HAInsetListSurface(colors: colors))
            .background {
                if colors == nil {
                    Color(uiColor: .systemGroupedBackground)
                        .ignoresSafeArea()
                }
            }
    }
}
#endif
