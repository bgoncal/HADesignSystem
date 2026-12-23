#if !os(watchOS)
import HADesignSystemKit
import HAIconicKit
import SwiftUI

/// A page and what stands on it, under a theme with text colours of its own. Gallery scaffolding,
/// not a component.
struct ThemedTextExample: View {
    let palette: HAThemePalette
    let page: Color

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
            HAHeadingCard(heading: "Living room", icon: .sofaIcon) {
                HABadge("21.5 °C", icon: .thermometerIcon)
            }
            HAHeadingCard(heading: "Upstairs", style: .subtitle)
            HATileCard(icon: .lightbulbIcon, primary: "Ceiling", secondary: "On")
            HACard(header: "Header") {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                    Text("Text without a colour of its own")
                    Text("Secondary text")
                        .haSecondaryText()
                    Button("A button keeps the tint") {}
                }
                .padding([.horizontal, .bottom], DesignSystem.Spaces.two)
            }
        }
        .padding(DesignSystem.Spaces.two)
        .haThemedText()
        .background(page)
        .environment(\.haThemePalette, palette)
    }
}

#Preview {
    ThemedTextExample(palette: .galleryNight, page: .black)
}
#endif
