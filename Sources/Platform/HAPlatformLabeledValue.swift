#if !os(watchOS)
import SwiftUI

/// What a field is called and what it holds, side by side as the system's forms show them, or the
/// one over the other where a line does not hold both.
struct HAPlatformLabeledValue<Value: View>: View {
    let label: String?
    /// What the field holds, told the side it is aligned to.
    @ViewBuilder let value: (HorizontalAlignment) -> Value

    var body: some View {
        if let label, !label.isEmpty {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: DesignSystem.Spaces.two) {
                    Text(label)
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                    Spacer(minLength: .zero)
                    value(.trailing)
                        .lineLimit(1)
                }
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                    HAPlatformLabel(text: label)
                    value(.leading)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        } else {
            value(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

#Preview {
    Form {
        HAPlatformLabeledValue(label: "Mode") { _ in Text(verbatim: "Single") }
        HAPlatformLabeledValue(label: "What the automation does when it runs again") { _ in
            Text(verbatim: "Starts over from its first action")
        }
    }
}
#endif
