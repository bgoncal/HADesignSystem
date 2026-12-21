#if !os(watchOS)
import UIKit

/// What kind of text an ``HAInput`` takes: the `type` of the frontend's `ha-input`, which decides
/// the keyboard it opens, what the system may fill in for it, and whether what is typed is hidden.
///
/// The frontend's other types (`date`, `time`, `color`…) open the browser's own pickers; a form
/// asking for one of those draws the matching input of this package instead.
public enum HAInputType: String, CaseIterable, Sendable {
    case text
    case search
    case tel
    case url
    case email
    case password
    case number

    /// The keyboard the field opens.
    public var keyboardType: UIKeyboardType {
        switch self {
        case .text, .search, .password: .default
        case .tel: .phonePad
        case .url: .URL
        case .email: .emailAddress
        // The keypad with a minus and a decimal point, which a number may need.
        case .number: .numbersAndPunctuation
        }
    }

    /// What the system may offer to fill the field with.
    public var textContentType: UITextContentType? {
        switch self {
        case .text, .search, .number: nil
        case .tel: .telephoneNumber
        case .url: .URL
        case .email: .emailAddress
        case .password: .password
        }
    }

    /// Whether what is typed is hidden until asked to show it.
    public var isSecure: Bool {
        self == .password
    }

    /// Whether what is typed is left as typed, with no capitals and no corrections: everything a
    /// machine reads rather than a person.
    public var keepsCase: Bool {
        self != .text
    }
}
#endif
