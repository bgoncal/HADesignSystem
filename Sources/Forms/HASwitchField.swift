#if !os(watchOS)
import SwiftUI

/// A yes or no question of a form: what it asks on the start side, what it is for under it, and the
/// switch at the end. The SwiftUI counterpart of the frontend's `ha-selector-boolean`, an
/// `ha-switch` with its label turned to the start.
///
/// In the system's look (``HAComponentStyle``) it is the system's switch and its label.
public struct HASwitchField: View {
    @Environment(\.haComponentStyle) private var style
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
        Group {
            if style.isPlatform {
                platformField
            } else {
                frontendField
            }
        }
        .disabled(isDisabled)
    }

    private var platformField: some View {
        HAPlatformFieldBox {
            Toggle(isOn: $isOn) {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.micro) {
                    Text(label)
                    if let helper {
                        Text(helper)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            .toggleStyle(.switch)
        }
    }

    private var frontendField: some View {
        Toggle(isOn: $isOn) {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                Text(label)
                    .haFont(.system(size: 14))
                    .haTextStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)
                if let helper {
                    Text(helper)
                        .haFont(.system(size: 14))
                        .haTextStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .toggleStyle(.haSwitch)
        .frame(minHeight: 56)
    }
}

#Preview("Platform") {
    Form {
        HASwitchField(label: "Use SSL", helper: "For a device that asks for it.", isOn: .constant(true))
    }
    .haComponentStyle(.platformRow)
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
