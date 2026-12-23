#if !os(watchOS)
import SFSafeSymbols
import SwiftUI

/// The checkmark on the accent color that finishes what a screen or sheet is for, in its toolbar.
///
/// The counterpart of ``CloseButton``: the system's own confirm button where there is one. Its title is
/// not drawn, VoiceOver reads it.
///
/// Frontend counterpart: the `ha-button` with "Done" or "Save" in a dialog's or an edit mode's header.
public struct ConfirmButton: View {
    private let title: String
    private let action: () -> Void

    public init(_ title: String, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    public var body: some View {
        if #available(iOS 26.0, *) {
            Button(role: .confirm, action: action) {
                label
            }
        } else {
            Button(action: action) {
                label
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.capsule)
        }
    }

    private var label: some View {
        Label(title, systemSymbol: .checkmark)
            .labelStyle(.iconOnly)
    }
}

#Preview {
    NavigationStack {
        Color.clear
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    ConfirmButton("Done") {}
                }
            }
    }
}

extension ConfirmButton: FrontendComponent {
    public static var frontendComponentName: String { "ha-button" }
    public static var frontendComponentVersion: String { "2026-08-28" }
}

#endif
