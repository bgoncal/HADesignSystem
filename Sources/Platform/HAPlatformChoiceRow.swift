#if !os(watchOS)
import SFSafeSymbols
import SwiftUI

/// One choice among several in the system's look: what it is called, and a check mark while it is
/// chosen.
struct HAPlatformChoiceRow: View {
    let title: String
    var detail: String?
    var image: Image?
    let isSelected: Bool
    var isDisabled = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                if let image {
                    image
                        .resizable()
                        .scaledToFit()
                        .frame(height: 40)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .foregroundStyle(.primary)
                    if let detail, !detail.isEmpty {
                        Text(detail)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: .zero)
                Image(systemSymbol: .checkmark)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Color.haPrimary)
                    .opacity(isSelected ? 1 : 0)
                    .accessibilityHidden(true)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
        .opacity(isDisabled ? 0.5 : 1)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    Form {
        HAPlatformChoiceRow(title: "Single", detail: "Do not start a new run", isSelected: true) {}
        HAPlatformChoiceRow(title: "Restart", isSelected: false) {}
    }
}
#endif
