#if !os(watchOS)
import SwiftUI

/// What an inset list is drawn over, and the text on it. It changes nothing without a theme's colours.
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
    }
}
#endif
