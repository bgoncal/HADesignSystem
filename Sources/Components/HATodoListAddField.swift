import SwiftUI

/// The field at the top of an ``HATodoListCard`` that adds an item: what is typed, and what adds it.
///
/// Frontend counterpart: `hui-todo-list-card`'s `.addRow`, an `ha-input` with a plus button at its end.
public struct HATodoListAddField {
    public let placeholder: String
    public let text: Binding<String>
    public let isDisabled: Bool
    /// Adds what was typed: on the plus button, and on the keyboard's Done.
    public let onAdd: () -> Void

    public init(placeholder: String, text: Binding<String>, isDisabled: Bool = false, onAdd: @escaping () -> Void) {
        self.placeholder = placeholder
        self.text = text
        self.isDisabled = isDisabled
        self.onAdd = onAdd
    }
}

extension HATodoListAddField: FrontendComponent {
    public static var frontendComponentName: String { "hui-todo-list-card" }
    public static var frontendComponentVersion: String { "2026-12-21" }
}
