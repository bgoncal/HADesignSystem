#if !os(watchOS)
import HADesignSystemKit
import SwiftUI

/// The top of a dialog over the page it covers, as its sheet draws it. Gallery scaffolding, not a
/// component: a sheet cannot be part of a picture.
struct DialogSurfaceExample: View {
    let palette: HAThemePalette?

    var body: some View {
        VStack(spacing: DesignSystem.Spaces.one) {
            HATileCard(icon: .lightbulbIcon, primary: "Ceiling", secondary: "On")
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                Text("Ceiling")
                    .font(.headline)
                    .haTextStyle(.primary)
                Text("Changed five minutes ago")
                    .haTextStyle(.secondary)
            }
            .haThemedText()
            .padding(DesignSystem.Spaces.three)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                HADialogSurfaceBackground()
            }
        }
        .padding([.top, .horizontal], DesignSystem.Spaces.two)
        .haPageBackground(HAPageBackground(color: Color(red: 0.55, green: 0.7, blue: 0.85)))
        .environment(\.haThemePalette, palette)
    }
}

#Preview {
    DialogSurfaceExample(palette: .galleryDialog)
}
#endif
