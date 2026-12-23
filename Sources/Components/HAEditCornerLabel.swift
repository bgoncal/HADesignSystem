#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// The round icon that sits on the corner of a card being edited, over what the card shows: the label
/// of the menu that edits it. The "more" button of the frontend's `hui-card-edit-mode`.
///
/// It is drawn small in its own top trailing corner, and touched further in, over the card it belongs to:
/// further out it would cover the card beside it.
public struct HAEditCornerLabel: View {
    private let icon: MaterialDesignIcons

    private static let size: CGFloat = 28
    private static let touchSize: CGFloat = 44

    public init(icon: MaterialDesignIcons = .dotsVerticalIcon) {
        self.icon = icon
    }

    public var body: some View {
        MaterialDesignIconsImage(icon: icon, size: 20)
            .haTextStyle(.primary)
            .frame(width: Self.size, height: Self.size)
            .background(Color.haSecondaryBackground, in: Circle())
            .overlay { Circle().strokeBorder(Color.haDivider, lineWidth: 1) }
            .frame(width: Self.touchSize, height: Self.touchSize, alignment: .topTrailing)
            .contentShape(Rectangle())
    }
}

#Preview {
    HAEditCornerLabel()
        .padding()
}

extension HAEditCornerLabel: FrontendComponent {
    public static var frontendComponentName: String { "hui-card-edit-mode" }
    public static var frontendComponentVersion: String { "2026-12-23" }
}
#endif
