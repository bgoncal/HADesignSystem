#if !os(watchOS)
import SwiftUI

/// The part of the page's filtered background a surface is over. Draws nothing where the page has
/// none, or when it was filtered for a theme with another filter than the surface's own.
struct HAPageBackdropView: View {
    @Environment(\.haPageBackdrop) private var backdrop
    let filter: HABackdropFilter

    var body: some View {
        if let backdrop, !filter.isNone, backdrop.filter == filter {
            GeometryReader { proxy in
                let surface = proxy.frame(
                    in: .named(backdrop.scrolls ? HAPageBackdrop.contentSpace : HAPageBackdrop.space)
                )
                Image(uiImage: backdrop.picture)
                    .resizable()
                    .frame(width: backdrop.frame.width, height: backdrop.frame.height)
                    .offset(x: backdrop.frame.minX - surface.minX, y: backdrop.frame.minY - surface.minY)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }
}

#Preview {
    HACard {
        Text("On a blurred page").padding()
    }
    .padding()
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .haPageBackground(HAPageBackground(
        color: .haCardBackground,
        layers: [HAPageBackgroundLayer(content: .gradient(HAPageBackgroundGradient(
            direction: .angle(135),
            stops: [.init(color: .haPrimary, location: 0), .init(color: .haWarningColor, location: 1)]
        )))]
    ))
    .environment(\.haThemePalette, HAThemePalette(
        id: "preview",
        light: ["ha-card-background": HAThemeRGBA(red: 255, green: 255, blue: 255, alpha: 0.3)],
        dark: [:],
        lightMetrics: HAThemeMetrics(filters: ["ha-card-backdrop-filter": HABackdropFilter([.blur(8)])])
    ))
}
#endif
