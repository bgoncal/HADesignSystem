#if !os(watchOS)
import SwiftUI

/// What a dialog is drawn on: the theme's surface for it, or the card's colour, over a system
/// material when the surface is see-through and the theme blurs what is behind it. The material
/// stands in for the theme's filter: the system does not let its blur or its colours be set.
public struct HADialogSurfaceBackground: View {
    @Environment(\.haThemePalette) private var palette
    @Environment(\.colorScheme) private var colorScheme

    public init() {}

    public var body: some View {
        let surface = HADialogSurface(palette: palette ?? HAThemeStore.current, isDark: colorScheme == .dark)
        ZStack {
            if surface.isSeeThrough {
                switch surface.blur {
                case .none:
                    EmptyView()
                case .thin:
                    Rectangle().fill(.ultraThinMaterial)
                case .regular:
                    Rectangle().fill(.thinMaterial)
                case .thick:
                    Rectangle().fill(.regularMaterial)
                }
            }
            surface.color.map { Color($0) } ?? .haCardBackground
        }
        .ignoresSafeArea()
    }
}

#Preview {
    HADialogSurfaceBackground()
}
#endif
