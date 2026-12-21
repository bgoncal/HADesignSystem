#if !os(watchOS)
import SwiftUI

/// One choice among a few, each with its radio button ahead of what it is called, all in sight. The
/// SwiftUI counterpart of the frontend's `ha-radio-group` with its `ha-radio-option`s, which a
/// select selector draws in its `list` mode.
public struct HARadioGroup<ID: Hashable>: View {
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
        VStack(alignment: .leading, spacing: .zero) {
            if let label {
                Text(label)
                    .font(.system(size: 14))
                    .foregroundStyle(Color(uiColor: .label))
                    .padding(.bottom, DesignSystem.Spaces.half)
            }
            ForEach(options) { option in
                let isSelected = selection == option.id
                Button {
                    selection = option.id
                } label: {
                    HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                        Circle()
                            .strokeBorder(isSelected ? Color.haPrimary : Color.haOnNeutralQuiet, lineWidth: 2)
                            .overlay {
                                if isSelected {
                                    Circle().fill(Color.haPrimary).padding(5)
                                }
                            }
                            .frame(width: 20, height: 20)
                        Text(option.label)
                            .font(.system(size: 14))
                            .foregroundStyle(Color(uiColor: .label))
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
