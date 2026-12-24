#if !os(watchOS)
import HAIconicKit
import SFSafeSymbols
import SwiftUI

/// One of the things a field holds, in the system's look: the red button that takes it out, as in
/// Contacts, its icon and its name.
struct HAPlatformPickedRow: View {
    let title: String
    var detail: String?
    var icon: MaterialDesignIcons?
    /// Takes it out; `nil` where the field cannot be changed.
    let onRemove: (() -> Void)?

    var body: some View {
        HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
            if let onRemove {
                Button(action: onRemove) {
                    Image(systemSymbol: .minusCircleFill)
                        .symbolRenderingMode(.multicolor)
                        .imageScale(.large)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.borderless)
                .accessibilityLabel(HADesignSystemEnvironment.current.strings.removeChip)
                .accessibilityValue(title)
            }
            if let icon {
                MaterialDesignIconsImage(icon: icon, size: 24)
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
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
            Spacer(minLength: .zero)
        }
    }
}

#Preview {
    Form {
        HAPlatformPickedRow(title: "Kitchen", detail: "Ceiling light", icon: .lightbulbIcon) {}
        HAPlatformPickedRow(title: "Desk lamp", onRemove: nil)
    }
}
#endif
