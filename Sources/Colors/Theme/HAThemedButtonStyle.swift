#if !os(watchOS)
import SwiftUI

/// The system's own button, in its own colours, under themed text: a foreground style reaches a
/// button's label as well, which would draw every text button as if it were text.
struct HAThemedButtonStyle: PrimitiveButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        if configuration.role == .destructive {
            Button(configuration).buttonStyle(.automatic).foregroundStyle(Color.red)
        } else {
            Button(configuration).buttonStyle(.automatic).foregroundStyle(.tint)
        }
    }
}
#endif
