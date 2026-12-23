#if !os(watchOS)
import SwiftUI

/// The system's row of a label and a value, with the value still fainter than its label: a
/// foreground style set around a list reaches both. Both are in the theme's font, where it has one.
struct HAInsetListValueStyle: LabeledContentStyle {
    func makeBody(configuration: Configuration) -> some View {
        LabeledContent {
            configuration.content
                .foregroundStyle(.secondary)
        } label: {
            configuration.label
        }
        .haThemedFont()
        .labeledContentStyle(.automatic)
    }
}
#endif
