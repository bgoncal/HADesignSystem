#if !os(watchOS)
@testable import HADesignSystemKit
import SwiftUI
import Testing
import UIKit

@MainActor
struct HACodeEditorTests {
    @Test func aNewLineStartsWhereTheOneBeforeDid() {
        let text = "views:\n  - title: One\n    cards: []"
        #expect(HACodeEditorCoordinator.indentation(ofLineAt: 6, in: text)?.isEmpty == true)
        #expect(HACodeEditorCoordinator.indentation(ofLineAt: 21, in: text) == "  ")
        #expect(HACodeEditorCoordinator.indentation(ofLineAt: (text as NSString).length, in: text) == "    ")
        // The cursor is inside the blanks.
        #expect(HACodeEditorCoordinator.indentation(ofLineAt: 8, in: text) == " ")
        #expect(HACodeEditorCoordinator.indentation(ofLineAt: 100, in: text) == nil)
    }

    @Test func whatIsTypedIsTold() {
        var written = "a: 1"
        let coordinator = HACodeEditorCoordinator(text: Binding(get: { written }, set: { written = $0 }))
        let view = UITextView()
        view.delegate = coordinator
        view.text = "  a: 1"
        #expect(!coordinator.textView(
            view,
            shouldChangeTextIn: NSRange(location: 6, length: 0),
            replacementText: "\n"
        ))
        #expect(view.text == "  a: 1\n  ")
        coordinator.textViewDidChange(view)
        #expect(written == "  a: 1\n  ")
        #expect(coordinator.textView(view, shouldChangeTextIn: NSRange(location: 0, length: 0), replacementText: "b"))
    }
}
#endif
