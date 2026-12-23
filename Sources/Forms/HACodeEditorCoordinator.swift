#if canImport(UIKit) && !os(watchOS)
import SwiftUI
import UIKit

/// Tells ``HACodeEditor`` what was typed, and keeps the indentation of a line on the next one.
public final class HACodeEditorCoordinator: NSObject, UITextViewDelegate {
    var text: Binding<String>

    init(text: Binding<String>) {
        self.text = text
    }

    public func textViewDidChange(_ textView: UITextView) {
        text.wrappedValue = textView.text
    }

    public func textView(
        _ textView: UITextView,
        shouldChangeTextIn range: NSRange,
        replacementText replacement: String
    ) -> Bool {
        guard replacement == "\n",
              let indentation = Self.indentation(ofLineAt: range.location, in: textView.text), !indentation.isEmpty,
              let start = textView.position(from: textView.beginningOfDocument, offset: range.location),
              let end = textView.position(from: start, offset: range.length),
              let replaced = textView.textRange(from: start, to: end)
        else {
            return true
        }
        textView.replace(replaced, withText: "\n" + indentation)
        return false
    }

    /// The blanks a line begins with, as far as the cursor.
    static func indentation(ofLineAt location: Int, in text: String) -> String? {
        let text = text as NSString
        guard location <= text.length else {
            return nil
        }
        let line = text.lineRange(for: NSRange(location: location, length: 0))
        let before = text.substring(with: NSRange(location: line.location, length: location - line.location))
        return String(before.prefix { $0 == " " })
    }
}
#endif
