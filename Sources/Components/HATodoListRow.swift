import Foundation

/// One item of an ``HATodoListCard``'s section, already written out, with what a tap on it and on
/// its tick does.
///
/// Frontend counterpart: an item `hui-todo-list-card` renders, as an `ha-list-item-option`.
public struct HATodoListRow: Identifiable {
    public let id: String
    public let summary: String
    public let description: String?
    /// When it is due, already written out ("Today", "In 2 days").
    public let due: String?
    public let isOverdue: Bool
    public let isCompleted: Bool
    /// Ticks it off or back on; `nil` where the list cannot change its items.
    public let onToggle: (() -> Void)?
    /// What a tap on the rest of the row does: opens the item, or ticks it off.
    public let onTap: (() -> Void)?
    /// Removes it, for a list that can remove items but not change them: a bin at the row's end.
    public let onDelete: (() -> Void)?

    public init(
        id: String,
        summary: String,
        description: String? = nil,
        due: String? = nil,
        isOverdue: Bool = false,
        isCompleted: Bool = false,
        onToggle: (() -> Void)? = nil,
        onTap: (() -> Void)? = nil,
        onDelete: (() -> Void)? = nil
    ) {
        self.id = id
        self.summary = summary
        self.description = description
        self.due = due
        self.isOverdue = isOverdue
        self.isCompleted = isCompleted
        self.onToggle = onToggle
        self.onTap = onTap
        self.onDelete = onDelete
    }
}

extension HATodoListRow: FrontendComponent {
    public static var frontendComponentName: String { "hui-todo-list-card" }
    public static var frontendComponentVersion: String { "2026-12-21" }
}
