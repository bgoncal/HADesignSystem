#if !os(watchOS)
import SwiftUI

/// The line under a field of a form that says what it is for, or what is wrong with what was
/// entered. The SwiftUI counterpart of the frontend's `ha-input-helper-text`, and of a field's
/// `hint` and validation message.
public struct HAInputHelperText: View {
    @Environment(\.haComponentStyle) private var style
    private let text: String
    private let isError: Bool

    /// - Parameter isError: Colours it as a validation failure.
    public init(_ text: String, isError: Bool = false) {
        self.text = text
        self.isError = isError
    }

    public var body: some View {
        Group {
            if style.isPlatform {
                Text(text)
                    .font(.footnote)
                    .foregroundStyle(isError ? AnyShapeStyle(Color.haErrorColor) : AnyShapeStyle(.secondary))
            } else {
                Text(text)
                    .haFont(.system(size: 12))
                    .haTextStyle(.secondary, unless: isError ? Color.haErrorColor : nil)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        // A row of a form has its own margins, and what it helps with is right over it.
        .padding(.horizontal, style == .platformRow ? .zero : DesignSystem.Spaces.two)
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.one) {
        HAInputHelperText("The address you reach the device at.")
        HAInputHelperText("Invalid host", isError: true)
    }
    .padding()
}

extension HAInputHelperText: FrontendComponent {
    public static var frontendComponentName: String { "ha-input-helper-text" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
