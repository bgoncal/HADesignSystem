#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// A card that is one big button: a large icon over a name, optionally with the state under it. The
/// SwiftUI counterpart of the frontend's `hui-button-card`.
public struct HAButtonCard: View {
    private let name: String?
    private let icon: MaterialDesignIcons?
    private let color: Color
    private let state: String?
    @Environment(\.haCardFillsHeight) private var fillsHeight
    private let action: () -> Void

    /// - Parameters:
    ///   - name: Omit to show only the icon, the frontend's `show_name: false`.
    ///   - icon: Omit to show only the text, its `show_icon: false`.
    ///   - state: Shown under the name when the card is wired to an entity.
    public init(
        name: String? = nil,
        icon: MaterialDesignIcons? = nil,
        color: Color = .haDisabled,
        state: String? = nil,
        action: @escaping () -> Void
    ) {
        self.name = name
        self.icon = icon
        self.color = color
        self.state = state
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HACard {
                HAButtonCardLayout(hasIcon: icon != nil, fillsHeight: fillsHeight) {
                    if let icon {
                        // Drawn at the square the layout gives it, which a card a number of rows
                        // tall shrinks to leave its words room.
                        GeometryReader { proxy in
                            HAStateGlyph(icon: icon, size: min(proxy.size.width, proxy.size.height), color: color)
                                .frame(width: proxy.size.width, height: proxy.size.height)
                        }
                    }
                    if let name {
                        Text(name)
                            .font(DesignSystem.Font.body)
                            .lineLimit(1)
                    }
                    if let state {
                        Text(state)
                            .font(DesignSystem.Font.footnote)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(optional: name)
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HADashboardGrid(columns: 12) {
            HAButtonCard(name: "Bed light", icon: .lightbulbOffIcon, state: "Off") {}
                .environment(\.haCardFillsHeight, true)
                .haDashboardGridCell(columns: 4, rows: 2)
            HAButtonCard(icon: .lockIcon, color: .haSuccessColor) {}
                .environment(\.haCardFillsHeight, true)
                .haDashboardGridCell(columns: 3, rows: 1)
        }
        HAButtonCard(name: "Ceiling light", icon: .lightbulbIcon) {}
        HAButtonCard(name: "Ceiling light", icon: .lightbulbOnIcon, color: .haWarningColor, state: "On") {}
        HAButtonCard(icon: .powerIcon) {}
        HAButtonCard(name: "No icon") {}
    }
    .padding()
    .background(Color.haNeutralQuietFill)
}

extension HAButtonCard: FrontendComponent {
    public static var frontendComponentName: String { "hui-button-card" }
    public static var frontendComponentVersion: String { "2026-08-28" }
}

#endif
