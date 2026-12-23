#if !os(watchOS)
import SwiftUI

/// See ``SwiftUICore/View/haDialogSheet()``.
struct HADialogSheetModifier: ViewModifier {
    @Environment(\.haThemePalette) private var palette
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        let surface = HADialogSurface(palette: palette ?? HAThemeStore.current, isDark: colorScheme == .dark)
        if #available(iOS 16.4, macCatalyst 16.4, *) {
            if surface.isSeeThrough {
                content
                    .presentationBackground {
                        HADialogSurfaceBackground()
                            .environment(\.haThemePalette, palette)
                            .environment(\.colorScheme, colorScheme)
                    }
                    .presentationCornerRadius(surface.cornerRadius.map { CGFloat($0) })
            } else {
                content.presentationCornerRadius(surface.cornerRadius.map { CGFloat($0) })
            }
        } else {
            content
        }
    }
}
#endif
