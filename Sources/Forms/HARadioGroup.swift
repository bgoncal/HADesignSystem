#if !os(watchOS)
import SwiftUI

/// One choice among a few, each with its radio button ahead of what it is called, all in sight. The
/// SwiftUI counterpart of the frontend's `ha-radio-group` with its `ha-radio-option`s, which a
/// select selector draws in its `list` mode.
///
/// In the system's look (``HAComponentStyle``) each choice is a row, the one made with a check mark.
public struct HARadioGroup<ID: Hashable>: View {
    @Environment(\.haComponentStyle) private var style
    @Binding private var selection: ID?
    private let label: String?
    private let options: [HAChoiceOption<ID>]
    private let isDisabled: Bool

    public init(label: String?, options: [HAChoiceOption<ID>], selection: Binding<ID?>, isDisabled: Bool = false) {
        self.label = label
        self.options = options
        _selection = selection
        self.isDisabled = isDisabled
    }

    public var body: some View {
        if style.isPlatform {
            platformField
        } else {
            frontendField
        }
    }

    private var platformField: some View {
        HAPlatformRows(label: label) {
            ForEach(options) { option in
                HAPlatformChoiceRow(
                    title: option.label,
                    isSelected: selection == option.id,
                    isDisabled: isDisabled || option.isDisabled
                ) {
                    selection = option.id
                }
            }
        }
    }

    private var frontendField: some View {
        VStack(alignment: .leading, spacing: .zero) {
            if let label {
                Text(label)
                    .haFont(.system(size: 14))
                    .haTextStyle(.primary)
                    .padding(.bottom, DesignSystem.Spaces.half)
            }
            ForEach(options) { option in
                let isSelected = selection == option.id
                Button {
                    selection = option.id
                } label: {
                    HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                        Circle()
                            .strokeBorder(HAFormLabelStyle(isActive: isSelected), lineWidth: 2)
                            .overlay {
                                if isSelected {
                                    Circle().fill(Color.haPrimary).padding(5)
                                }
                            }
                            .frame(width: 20, height: 20)
                        Text(option.label)
                            .haFont(.system(size: 14))
                            .haTextStyle(.primary)
                            .multilineTextAlignment(.leading)
                        Spacer(minLength: .zero)
                    }
                    .frame(minHeight: 40)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(isDisabled || option.isDisabled)
                .opacity(isDisabled || option.isDisabled ? 0.5 : 1)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
    }
}

#Preview("Platform") {
    Form {
        HARadioGroup(
            label: "Mode",
            options: [HAChoiceOption(id: "auto", label: "Automatic"), HAChoiceOption(id: "manual", label: "Manual")],
            selection: .constant("auto")
        )
    }
    .haComponentStyle(.platformRow)
}

#Preview {
    HARadioGroup(
        label: "Mode",
        options: [
            HAChoiceOption(id: "auto", label: "Automatic"),
            HAChoiceOption(id: "manual", label: "Manual"),
            HAChoiceOption(id: "off", label: "Off", isDisabled: true),
        ],
        selection: .constant("auto")
    )
    .padding()
}

extension HARadioGroup: FrontendComponent {
    public static var frontendComponentName: String { "ha-radio-group" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
