#if !os(watchOS)
import SwiftUI

/// The rows of a component made of several, under what they are for and over what helps with them:
/// each a row of its own inside a `Form`, stacked in one box anywhere else.
struct HAPlatformRows<Content: View>: View {
    @Environment(\.haComponentStyle) private var style
    var label: String?
    var helper: String?
    @ViewBuilder let content: Content

    var body: some View {
        if style == .platformRow {
            Group {
                labelText
                content
                helperText
            }
            .font(.body)
        } else {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                HAPlatformFieldBox {
                    VStack(alignment: .leading, spacing: DesignSystem.Spaces.oneAndHalf) {
                        labelText
                        content
                    }
                    .padding(.vertical, DesignSystem.Spaces.half)
                }
                helperText
            }
        }
    }

    @ViewBuilder
    private var labelText: some View {
        if let label, !label.isEmpty {
            HAPlatformLabel(text: label)
        }
    }

    @ViewBuilder
    private var helperText: some View {
        if let helper {
            HAInputHelperText(helper)
        }
    }
}

#Preview {
    HAPlatformRows(label: "Rooms", helper: "Where it applies.") {
        Text(verbatim: "First")
        Text(verbatim: "Second")
    }
    .haComponentStyle(.platform)
    .padding()
}
#endif
