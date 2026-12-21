import HAIconicKit

/// An entry of the menu at the end of an ``HATodoListSection``'s heading.
///
/// Frontend counterpart: an `ha-dropdown-item` of `hui-todo-list-card`'s section menus.
public struct HATodoListAction: Identifiable {
    public let id: String
    public let title: String
    public let icon: MaterialDesignIcons
    /// Drawn in the error colour, as the frontend's `variant="danger"`.
    public let isDestructive: Bool
    public let action: () -> Void

    public init(
        id: String,
        title: String,
        icon: MaterialDesignIcons,
        isDestructive: Bool = false,
        action: @escaping () -> Void
    ) {
        self.id = id
        self.title = title
        self.icon = icon
        self.isDestructive = isDestructive
        self.action = action
    }
}

extension HATodoListAction: FrontendComponent {
    public static var frontendComponentName: String { "ha-dropdown-item" }
    public static var frontendComponentVersion: String { "2026-12-21" }
}
