#if !os(watchOS)
import SwiftUI

/// Several choices among a few, each with its checkbox ahead of what it is called. The SwiftUI
/// counterpart of the frontend's `ha-checkbox`, as a select selector lists them in its `list` mode
/// when it takes more than one.
///
/// In the system's look (``HAComponentStyle``) each choice is a row, those made with a check mark.
public struct HACheckboxList<ID: Hashable>: View {
    @Environment(\.haComponentStyle) private var style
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
                    isSelected: selection.contains(option.id),
                    isDisabled: isDisabled || option.isDisabled
                ) {
                    toggle(option.id)
                }
            }
        }
    }

    private func toggle(_ id: ID) {
        if selection.contains(id) {
            selection.removeAll { $0 == id }
        } else {
            selection.append(id)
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
                let isChecked = selection.contains(option.id)
                Button {
                    toggle(option.id)
                } label: {
                    HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(isChecked ? Color.haPrimary : Color.clear)
                            .overlay {
                                RoundedRectangle(cornerRadius: 3)
                                    .strokeBorder(HAFormLabelStyle(isActive: isChecked), lineWidth: 2)
                            }
                            .overlay {
                                if isChecked {
                                    MaterialDesignIconsImage(icon: .checkBoldIcon, size: 14)
                                        .foregroundStyle(.white)
                                }
                            }
                            .frame(width: 18, height: 18)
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
                .accessibilityAddTraits(isChecked ? .isSelected : [])
            }
        }
    }
}

#Preview("Platform") {
    Form {
        HACheckboxList(
            label: "Notify on",
            options: [HAChoiceOption(id: "open", label: "Opened"), HAChoiceOption(id: "close", label: "Closed")],
            selection: .constant(["open"])
        )
    }
    .haComponentStyle(.platformRow)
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
