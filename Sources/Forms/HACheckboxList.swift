#if !os(watchOS)
import SwiftUI

/// Several choices among a few, each with its checkbox ahead of what it is called. The SwiftUI
/// counterpart of the frontend's `ha-checkbox`, as a select selector lists them in its `list` mode
/// when it takes more than one.
public struct HACheckboxList<ID: Hashable>: View {
    @Binding private var selection: [ID]
    private let label: String?
    private let options: [HAChoiceOption<ID>]
    private let isDisabled: Bool

    public init(label: String?, options: [HAChoiceOption<ID>], selection: Binding<[ID]>, isDisabled: Bool = false) {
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
                let isChecked = selection.contains(option.id)
                Button {
                    if isChecked {
                        selection.removeAll { $0 == option.id }
                    } else {
                        selection.append(option.id)
                    }
                } label: {
                    HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(isChecked ? Color.haPrimary : Color.clear)
                            .overlay {
                                RoundedRectangle(cornerRadius: 3)
                                    .strokeBorder(isChecked ? Color.haPrimary : Color.haOnNeutralQuiet, lineWidth: 2)
                            }
                            .overlay {
                                if isChecked {
                                    MaterialDesignIconsImage(icon: .checkBoldIcon, size: 14)
                                        .foregroundStyle(.white)
                                }
                            }
                            .frame(width: 18, height: 18)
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
                .accessibilityAddTraits(isChecked ? .isSelected : [])
            }
        }
    }
}

#Preview {
    HACheckboxList(
        label: "Notify on",
        options: [
            HAChoiceOption(id: "open", label: "Opened"),
            HAChoiceOption(id: "close", label: "Closed"),
            HAChoiceOption(id: "jam", label: "Jammed"),
        ],
        selection: .constant(["open", "jam"])
    )
    .padding()
}

extension HACheckboxList: FrontendComponent {
    public static var frontendComponentName: String { "ha-checkbox" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
