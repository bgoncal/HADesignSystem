#if !os(watchOS)
import HADesignSystemKit
import HAIconicKit
import SwiftUI

/// See-through cards and a badge over stripes, which show whether what is behind them is blurred and
/// that each shows the part of the page it is over. Gallery scaffolding, not a component.
struct PageBackdropExample: View {
    let palette: HAThemePalette

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
            HABadge("21.5 °C", icon: .thermometerIcon)
            HATileCard(icon: .lightbulbIcon, primary: "Ceiling", secondary: "On")
            HATileCard(icon: .fanIcon, primary: "Fan", secondary: "Off")
        }
        .padding(DesignSystem.Spaces.three)
        .frame(maxWidth: .infinity)
        .haPageBackground(Self.stripes)
        .environment(\.haThemePalette, palette)
    }

    private static let stripes: HAPageBackground = {
        let colors = [Color(red: 0.1, green: 0.4, blue: 0.7), Color(red: 1, green: 0.75, blue: 0.3)]
        let count = 12
        let stops = (0 ..< count).flatMap { index in
            [0, 1].map { edge in
                Gradient.Stop(color: colors[index % 2], location: CGFloat(index + edge) / CGFloat(count))
            }
        }
        return HAPageBackground(
            color: .haNeutralQuietFill,
            layers: [HAPageBackgroundLayer(content: .gradient(HAPageBackgroundGradient(
                direction: .angle(135),
                stops: stops
            )))]
        )
    }()
}

#Preview {
    PageBackdropExample(palette: .galleryFrosted)
}
#endif
