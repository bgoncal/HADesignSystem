#if !os(watchOS)
import SwiftUI

/// The colours a button of the system's has by itself: its tint, red for one that destroys, and
/// faint when it cannot be used.
struct HAThemedButtonColors: ViewModifier {
    @Environment(\.isEnabled) private var isEnabled
    let role: ButtonRole?

    func body(content: Content) -> some View {
        if !isEnabled {
            content.foregroundStyle(.tertiary)
        } else if role == .destructive {
            content.foregroundStyle(Color.red)
        } else {
            content.foregroundStyle(.tint)
        }
    }
}
#endif
