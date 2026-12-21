#if !os(watchOS)
import SwiftUI

/// The line under a field of a form that says what it is for, or what is wrong with what was
/// entered. The SwiftUI counterpart of the frontend's `ha-input-helper-text`, and of a field's
/// `hint` and validation message.
public struct HAInputHelperText: View {
    private let text: String
    private let isError: Bool

    /// - Parameter isError: Colours it as a validation failure.
    public init(_ text: String, isError: Bool = false) {
        self.text = text
        self.isError = isError
    }

    public var body: some View {
        Text(text)
            .font(.system(size: 12))
            .foregroundStyle(isError ? Color.haErrorColor : Color(uiColor: .secondaryLabel))
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, DesignSystem.Spaces.two)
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
