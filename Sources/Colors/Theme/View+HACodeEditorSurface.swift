#if !os(watchOS)
import SwiftUI

public extension View {
    /// Draws a text editor for code on the theme's `--code-editor-background-color`. Without one it
    /// is on what it was: the system's, or the colour given.
    func haCodeEditorSurface(otherwise color: Color? = nil) -> some View {
        modifier(HACodeEditorSurface(fallback: color))
    }
}

private struct HACodeEditorSurface: ViewModifier {
    @Environment(\.haThemePalette) private var palette
    @Environment(\.colorScheme) private var colorScheme

    let fallback: Color?

    func body(content: Content) -> some View {
        let own = (palette ?? HAThemeStore.current)?
            .ownColor("code-editor-background-color", isDark: colorScheme == .dark)
        if let color = own.map({ Color($0) }) ?? fallback {
            content
                .scrollContentBackground(.hidden)
                .background(color)
        } else {
            content
        }
    }
}

#Preview {
    TextEditor(text: .constant("light.turn_on"))
        .haCodeEditorSurface(otherwise: .haFormBackground)
        .padding()
}
#endif
