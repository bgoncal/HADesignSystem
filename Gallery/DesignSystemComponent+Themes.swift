#if !os(watchOS)
import HADesignSystemKit
import HAIconicKit
import SwiftUI

/// The variants that show a theme at work: the same card under the surfaces community themes ask
/// for through the variables the frontend's `ha-card` reads. Kept apart from the rest of the
/// library because each sets a theme of its own around what it shows.
extension DesignSystemComponent {
    var themeVariants: [DesignSystemComponentVariant] {
        switch self {
        case .haCardThemed:
            [
                .init("Glass: see-through, thin light border, highlight and soft shadow") {
                    ThemedCardExample(palette: .galleryGlass, backdrop: .gradient)
                },
                .init("Flat: square, no border, no shadow") {
                    ThemedCardExample(palette: .galleryFlat, backdrop: .plain)
                },
                .init("Pill: large radius, tinted, coloured border and shadow") {
                    ThemedCardExample(palette: .galleryPill, backdrop: .plain)
                },
                .init("Raised keeps its own shadow until the theme sets one") {
                    HStack(spacing: DesignSystem.Spaces.two) {
                        HACard(raised: true) { Text("No theme").padding() }
                        HACard(raised: true) { Text("Theme: none").padding() }
                            .environment(\.haThemePalette, .galleryFlat)
                    }
                    .padding(DesignSystem.Spaces.two)
                },
            ]
        default:
            []
        }
    }
}
#endif
