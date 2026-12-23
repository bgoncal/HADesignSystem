#if !os(watchOS)
import SwiftUI

/// One tab as ``HATabGroup`` draws it, on its own: for a bar whose tabs also carry a menu or can be
/// dragged, as the views of a dashboard being edited. The frontend's `ha-tab-group-tab`.
public struct HATab: View {
    private let item: HATabItem
    private let isActive: Bool
    private let narrow: Bool
    private let action: () -> Void

    /// - Parameter narrow: Stacks the tab's icon over its name instead of setting them side by side.
    public init(_ item: HATabItem, isActive: Bool, narrow: Bool = false, action: @escaping () -> Void) {
        self.item = item
        self.isActive = isActive
        self.narrow = narrow
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            // Icon over name when narrow, beside it otherwise — the frontend flips the
            // flex direction on the same markup.
            Group {
                if narrow {
                    VStack(spacing: DesignSystem.Spaces.half) { content }
                } else {
                    HStack(spacing: DesignSystem.Spaces.one) { content }
                }
            }
            .haTextStyle(.primary, unless: isActive ? Color.haPrimary : nil)
            .padding(.horizontal, DesignSystem.Spaces.four)
            .frame(height: 48)
            .overlay(alignment: .bottom) {
                if isActive {
                    Rectangle()
                        .fill(Color.haPrimary)
                        .frame(height: 2)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .haHapticOnTap(.step)
        .accessibilityAddTraits(isActive ? .isSelected : [])
    }

    @ViewBuilder
    private var content: some View {
        if let icon = item.icon {
            MaterialDesignIconsImage(icon: icon, size: 20)
        }
        Text(item.name)
            .haFont(.body)
            .lineLimit(1)
    }
}

#Preview {
    HStack(spacing: .zero) {
        HATab(HATabItem(id: "general", name: "General", icon: .cogIcon), isActive: true) {}
        HATab(HATabItem(id: "areas", name: "Areas", icon: .sofaIcon), isActive: false) {}
    }
}

extension HATab: FrontendComponent {
    public static var frontendComponentName: String { "ha-tab-group-tab" }
    public static var frontendComponentVersion: String { "2026-12-23" }
}
#endif
