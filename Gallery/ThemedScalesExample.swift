#if !os(watchOS)
import HADesignSystemKit
import HAIconicKit
import SwiftUI

/// The texts and the corners a theme's fonts and scales change. Gallery scaffolding, not a component.
struct ThemedScalesExample: View {
    let palette: HAThemePalette?

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
            HAHeadingCard(heading: "Living room", icon: .sofaIcon) {
                HABadge(icon: .thermometerIcon) { Text("21.5 °C") }
            }
            HAHeadingCard(heading: "Upstairs", style: .subtitle)
            HATileCard(icon: .lightbulbIcon, primary: "Ceiling", secondary: "On")
            HACard(header: "Header") {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                    Text("Text without a font of its own")
                    Text("A caption").haFont(.caption)
                    Text("light.ceiling").haFont(.footnote.monospaced())
                    HAControlSlider(value: .constant(60))
                        .frame(height: 42)
                    Button("Save") {}
                        .buttonStyle(.haCompact())
                }
                .padding([.horizontal, .bottom], DesignSystem.Spaces.two)
            }
        }
        .padding(DesignSystem.Spaces.two)
        .haThemedText()
        .environment(\.haThemePalette, palette)
    }
}

#Preview {
    ThemedScalesExample(palette: .galleryScales)
}
#endif
