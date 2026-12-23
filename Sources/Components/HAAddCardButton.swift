#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// The empty place at the end of what is being edited that adds one more to it: a dashed box with a
/// plus. The `.add` button of the frontend's `hui-grid-section`, and of its views.
public struct HAAddCardButton: View {
    @Environment(\.haRadii) private var radii

    private let title: String
    private let icon: MaterialDesignIcons
    private let showsTitle: Bool
    private let action: () -> Void

    private static let lineWidth: CGFloat = 2

    /// The height of the button where nothing asks for more: a row of the grid of cards.
    public static let height: CGFloat = 56

    /// - Parameters:
    ///   - title: what it adds, read by VoiceOver when it is not shown.
    ///   - showsTitle: whether there is room for the words beside the plus.
    public init(
        _ title: String,
        icon: MaterialDesignIcons = .plusIcon,
        showsTitle: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.showsTitle = showsTitle
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: DesignSystem.Spaces.one) {
                MaterialDesignIconsImage(icon: icon, size: 24)
                if showsTitle {
                    Text(title)
                        .haFont(.system(size: 14, weight: .medium))
                        .multilineTextAlignment(.leading)
                }
            }
            .haTextStyle(.primary)
            .padding(.horizontal, DesignSystem.Spaces.one)
            .frame(maxWidth: .infinity, minHeight: Self.height, maxHeight: .infinity)
            .overlay {
                RoundedRectangle(cornerRadius: radii.card)
                    .inset(by: Self.lineWidth / 2)
                    .stroke(Color.haPrimary, style: StrokeStyle(lineWidth: Self.lineWidth, dash: [6, 4]))
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }
}

#Preview {
    VStack {
        HAAddCardButton("Add card") {}
        HAAddCardButton("Create section", icon: .viewGridPlusIcon, showsTitle: true) {}
    }
    .fixedSize(horizontal: false, vertical: true)
    .padding()
}

extension HAAddCardButton: FrontendComponent {
    public static var frontendComponentName: String { "hui-grid-section" }
    public static var frontendComponentVersion: String { "2026-12-23" }
}
#endif
