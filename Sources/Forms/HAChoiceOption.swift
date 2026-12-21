import Foundation

/// One choice of a list of them: what choosing it sets, what it is called, and whether it can be
/// chosen. The frontend's `SelectOption`, for ``HARadioGroup`` and ``HACheckboxList``.
public struct HAChoiceOption<ID: Hashable>: Identifiable {
    public let id: ID
    public let label: String
    public let isDisabled: Bool

    public init(id: ID, label: String, isDisabled: Bool = false) {
        self.id = id
        self.label = label
        self.isDisabled = isDisabled
    }
}
