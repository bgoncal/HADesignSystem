#if !os(watchOS)
import SwiftUI

/// What an inset list is drawn over, and the text on it. Without a theme's colours it
/// changes nothing but the edge under the top bar.
struct HAInsetListSurface: ViewModifier {
    let colors: HAInsetListColors?

    func body(content: Content) -> some View {
        content
            .modifier(HAInsetListTextLevels(colors: colors))
            // The headers and footers of the sections are in the system's own fonts.
            .haSystemFont()
            .haThemedText()
            .transformEnvironment(\.haThemePalette) { palette in
                if let colors {
                    palette = colors.palette
                }
            }
            .transformEnvironment(\.colorScheme) { scheme in
                if let colors {
                    scheme = colors.isDark ? .dark : .light
                }
            }
            .scrollContentBackground(colors == nil ? .automatic : .hidden)
            .background {
                if let colors {
                    Color(colors.page)
                        .ignoresSafeArea()
                }
            }
            .haThemedNavigationTitle()
            .haSoftTopEdge()
    }
}
#endif
