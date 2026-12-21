#if !os(watchOS)
import SwiftUI

/// A yes or no question of a form: what it asks on the start side, what it is for under it, and the
/// switch at the end. The SwiftUI counterpart of the frontend's `ha-selector-boolean`, an
/// `ha-switch` with its label turned to the start.
public struct HASwitchField: View {
    @Binding private var isOn: Bool
    private let label: String
    private let helper: String?
    private let isDisabled: Bool

    public init(label: String, helper: String? = nil, isOn: Binding<Bool>, isDisabled: Bool = false) {
        self.label = label
        self.helper = helper
        _isOn = isOn
        self.isDisabled = isDisabled
    }

    public var body: some View {
        Toggle(isOn: $isOn) {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                Text(label)
                    .font(.system(size: 14))
                    .foregroundStyle(Color(uiColor: .label))
                    .fixedSize(horizontal: false, vertical: true)
                if let helper {
                    Text(helper)
                        .font(.system(size: 14))
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .toggleStyle(.haSwitch)
        .frame(minHeight: 56)
        .disabled(isDisabled)
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.one) {
        HASwitchField(label: "Use SSL", isOn: .constant(true))
        HASwitchField(
            label: "Verify SSL certificate",
            helper: "Turn this off for a device with a certificate it signed itself.",
            isOn: .constant(false)
        )
    }
    .padding()
}

extension HASwitchField: FrontendComponent {
    public static var frontendComponentName: String { "ha-selector-boolean" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
