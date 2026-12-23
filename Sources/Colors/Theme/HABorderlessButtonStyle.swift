#if !os(watchOS)
import SwiftUI

/// The system's borderless button, for one that shares a row with others. It keeps its own colours
/// under themed text, where the system's would be drawn as if it were text.
public struct HABorderlessButtonStyle: PrimitiveButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        HABorderlessButton(configuration: configuration)
    }
}

private struct HABorderlessButton: View {
    @Environment(\.haThemedTextPalette) private var palette
    let configuration: PrimitiveButtonStyleConfiguration

    var body: some View {
        let button = Button(configuration).buttonStyle(.borderless)
        if palette == nil {
            button
        } else {
            button.modifier(HAThemedButtonColors(role: configuration.role))
        }
    }
}

public extension PrimitiveButtonStyle where Self == HABorderlessButtonStyle {
    static var haBorderless: HABorderlessButtonStyle {
        HABorderlessButtonStyle()
    }
}

#Preview {
    HAInsetList {
        HStack {
            Text("Row")
            Spacer()
            Button("Edit") {}
                .buttonStyle(.haBorderless)
        }
    }
}
#endif
