import Foundation

/// A group of an ``HATodoListCard``'s items under a heading: those to do, those with no status,
/// those done. The heading's menu holds what acts on the whole group.
///
/// Frontend counterpart: a `.header` of `hui-todo-list-card` and the items under it.
public struct HATodoListSection: Identifiable {
    public let id: String
    /// `nil` draws the items with no heading: the card's `hide_section_headers`.
    public let title: String?
    public let rows: [HATodoListRow]
    /// What the heading's menu offers, such as clearing the completed items. Empty, no menu.
    public let actions: [HATodoListAction]

    public init(id: String, title: String?, rows: [HATodoListRow], actions: [HATodoListAction] = []) {
        self.id = id
        self.title = title
        self.rows = rows
        self.actions = actions
    }
}

extension HATodoListSection: FrontendComponent {
    public static var frontendComponentName: String { "hui-todo-list-card" }
    public static var frontendComponentVersion: String { "2026-12-21" }
}
