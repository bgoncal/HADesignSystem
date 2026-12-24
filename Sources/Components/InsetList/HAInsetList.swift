#if !os(watchOS)
import SwiftUI

/// The system's inset grouped list, in the theme's colours: its page colour behind it, its card
/// colour under the sections and its text colours on both. Its rows fade out softly under the top bar.
/// Everything else about it is the system's.
///
/// Without a theme, or with one that leaves pages, cards and text alone, it is `List` with the
/// `insetGrouped` style and that soft edge. A row that sets a background of its own keeps it.
public struct HAInsetList<SelectionValue: Hashable, Content: View>: View {
    @Environment(\.haThemePalette) private var palette
    @Environment(\.colorScheme) private var colorScheme
    private let selection: Binding<Set<SelectionValue>>?
    private let content: Content

    /// - Parameter selection: the rows chosen while the list is being edited.
    public init(selection: Binding<Set<SelectionValue>>?, @ViewBuilder content: () -> Content) {
        self.selection = selection
        self.content = content()
    }

    public var body: some View {
        // The theme of this part of the screen, else the app's.
        let colors = HAInsetListColors(palette: palette ?? HAThemeStore.current, isDark: colorScheme == .dark)
        List(selection: selection) {
            // A row takes these from what is around it in the list, never from the list itself.
            Group {
                content
            }
            .listRowBackground(colors.map { Color($0.card) })
            .listRowSeparatorTint(colors?.separator.map(Color.init))
        }
        .listStyle(.insetGrouped)
        .modifier(HAInsetListSurface(colors: colors))
    }
}

public extension HAInsetList where SelectionValue == Never {
    init(@ViewBuilder content: () -> Content) {
        self.init(selection: nil, content: content)
    }
}

#Preview {
    HAInsetList {
        Section("Section") {
            Text("Row")
            Toggle("Switch", isOn: .constant(true))
        }
    }
}
#endif
