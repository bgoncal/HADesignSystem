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
        case .themedText:
            [
                .init("A theme with its own primary and secondary text colours") {
                    ThemedTextExample(palette: .galleryNight, page: .black)
                },
                .init("A theme without: the system's") {
                    ThemedTextExample(palette: .galleryFlat, page: .haNeutralQuietFill)
                },
            ]
        case .themedScales:
            [
                .init("No theme") {
                    ThemedScalesExample(palette: nil)
                },
                .init("Larger, bolder, in a serif, with corners twice as round") {
                    ThemedScalesExample(palette: .galleryScales)
                },
                .init("An installed font, smaller, and nothing rounded") {
                    ThemedScalesExample(palette: .gallerySquare)
                },
            ]
        case .pageBackground:
            [
                .init("Picture: cover") {
                    PageBackgroundExample(background: PageBackgroundExample.image(size: .cover))
                },
                .init("Picture: contain, at the bottom right") {
                    PageBackgroundExample(
                        background: PageBackgroundExample.image(size: .contain, position: .bottomTrailing)
                    )
                },
                .init("Picture: its own size, repeated, at 40%") {
                    PageBackgroundExample(
                        background: PageBackgroundExample.image(size: .auto, repeats: true, opacity: 0.4)
                    )
                },
                .init("Gradient: 135 degrees") {
                    PageBackgroundExample(background: PageBackgroundExample.gradient(.angle(135)))
                },
                .init("Gradient: to the top right corner") {
                    PageBackgroundExample(background: PageBackgroundExample.gradient(.corner(.topTrailing)))
                },
                .init("Gradient: outwards from the top") {
                    PageBackgroundExample(background: PageBackgroundExample.gradient(.ellipse(center: .top)))
                },
            ]
        case .insetList:
            [
                .init("No theme: the system's own") {
                    InsetListExample(palette: nil)
                },
                .init("A theme with dark cards and light text in either mode") {
                    InsetListExample(palette: .galleryNightList)
                },
                .init("A theme with see-through cards") {
                    InsetListExample(palette: .galleryGlassList)
                },
                .init("A theme that says nothing of pages, cards or text") {
                    InsetListExample(palette: .galleryFlat)
                },
            ]
        case .pageBackdrop:
            [
                .init("A theme that blurs the page behind its cards") {
                    PageBackdropExample(palette: .galleryFrosted)
                },
                .init("The same cards without the blur") {
                    PageBackdropExample(palette: .galleryGlass)
                },
            ]
        case .dialogSurface:
            [
                .init("Without a theme: the card's colour") {
                    DialogSurfaceExample(palette: nil)
                },
                .init("A theme with a see-through dialog") {
                    DialogSurfaceExample(palette: .galleryDialog)
                },
            ]
        default:
            []
        }
    }
}
#endif
