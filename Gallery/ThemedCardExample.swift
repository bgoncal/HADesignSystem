#if !os(watchOS)
import HADesignSystemKit
import HAIconicKit
import SwiftUI

/// A card with a header and a tile beside it, under a theme's palette, on a backdrop that shows
/// what the surface lets through. Gallery scaffolding, not a component.
struct ThemedCardExample: View {
    enum Backdrop {
        case plain
        case gradient
    }

    let palette: HAThemePalette
    let backdrop: Backdrop

    var body: some View {
        HStack(alignment: .top, spacing: DesignSystem.Spaces.two) {
            HACard(header: "Header") {
                Text("Card content")
                    .padding([.horizontal, .bottom], DesignSystem.Spaces.two)
            }
            HATileCard(icon: .lightbulbIcon, primary: "Ceiling", secondary: "On")
        }
        .padding(DesignSystem.Spaces.three)
        .background {
            switch backdrop {
            case .plain:
                Color.haNeutralQuietFill
            case .gradient:
                LinearGradient(
                    colors: [.haPrimary, .haWarningColor],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
        }
        .environment(\.haThemePalette, palette)
    }
}

#Preview {
    VStack {
        ThemedCardExample(palette: .galleryGlass, backdrop: .gradient)
        ThemedCardExample(palette: .galleryFlat, backdrop: .plain)
        ThemedCardExample(palette: .galleryPill, backdrop: .plain)
    }
}
#endif
