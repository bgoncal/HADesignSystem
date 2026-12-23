#if !os(watchOS)
import HADesignSystemKit
import SwiftUI

/// A list of the system's with the rows settings are made of, under a theme. Gallery scaffolding,
/// not a component.
struct InsetListExample: View {
    let palette: HAThemePalette?

    var body: some View {
        HAInsetList {
            Section {
                Text("A row of text")
                LabeledContent("With a value", value: "Value")
                VStack(alignment: .leading) {
                    Text("Two lines")
                    Text("The second is secondary")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Toggle("A switch", isOn: .constant(true))
                Button("A button keeps the tint") {}
                Button("Destructive", role: .destructive) {}
                Button("Not now") {}
                    .disabled(true)
                Button("A button that is a row") {}
                    .haTextTint()
                HStack {
                    Text("With a button in it")
                    Spacer()
                    Button("Edit") {}
                        .buttonStyle(.haBorderless)
                }
            } header: {
                Text("Header")
            } footer: {
                Text("A footer, on the page")
            }
        }
        .scrollDisabled(true)
        .frame(height: 590)
        .environment(\.haThemePalette, palette)
    }
}

#Preview {
    InsetListExample(palette: .galleryNightList)
}
#endif
