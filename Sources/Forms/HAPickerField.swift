#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// A field that holds one thing picked from a list: the box of the frontend's forms with the
/// thing's icon, its name under the field's label and what is said about it, a button that clears
/// it and an arrow. Tapping it opens the list, searchable, under the system's bar. The SwiftUI
/// counterpart of the frontend's `ha-picker-field` and the `ha-generic-picker` it opens.
///
/// In the system's look (``HAComponentStyle``) it is a row with what is picked at its end.
public struct HAPickerField: View {
    @Environment(\.haComponentStyle) private var style
    @State private var isPicking = false
    private let label: String
    private let value: String?
    private let items: [HAPickerItem]
    private let helper: String?
    private let placeholder: String?
    private let placeholderIcon: MaterialDesignIcons?
    private let unknownItemText: String?
    private let allowsCustomValue: Bool
    private let isRequired: Bool
    private let isClearable: Bool
    private let isDisabled: Bool
    private let onChange: (String?) -> Void

    /// - Parameters:
    ///   - value: The id of the thing picked. One the items do not hold is shown as it is, with
    ///     `unknownItemText` under it.
    ///   - placeholder: What stands while nothing is picked, under the field's label.
    ///   - placeholderIcon: The icon in front of the field while nothing is picked.
    ///   - allowsCustomValue: Takes what is typed in the list's search as a value of its own.
    ///   - isClearable: Offers to clear what is picked, where the field is not required.
    ///   - onChange: Called with the id picked, or `nil` once cleared.
    public init(
        label: String,
        value: String?,
        items: [HAPickerItem],
        helper: String? = nil,
        placeholder: String? = nil,
        placeholderIcon: MaterialDesignIcons? = nil,
        unknownItemText: String? = nil,
        allowsCustomValue: Bool = false,
        isRequired: Bool = false,
        isClearable: Bool = true,
        isDisabled: Bool = false,
        onChange: @escaping (String?) -> Void
    ) {
        self.label = label
        self.value = value
        self.items = items
        self.helper = helper
        self.placeholder = placeholder
        self.placeholderIcon = placeholderIcon
        self.unknownItemText = unknownItemText
        self.allowsCustomValue = allowsCustomValue
        self.isRequired = isRequired
        self.isClearable = isClearable
        self.isDisabled = isDisabled
        self.onChange = onChange
    }

    private var picked: HAPickerItem? {
        guard let value, !value.isEmpty else {
            return nil
        }
        return items.first { $0.id == value } ?? HAPickerItem(
            id: value,
            primary: value,
            secondary: allowsCustomValue ? nil : unknownItemText
        )
    }

    /// The label with the star of a field that has to be filled in.
    private func marked(_ text: String) -> String {
        isRequired ? "\(text) *" : text
    }

    private var smallLabel: some View {
        Text(marked(label))
            .haFont(.system(size: HAFormFieldMetrics.labelFontSize))
            .foregroundStyle(HAFormLabelStyle())
    }

    public var body: some View {
        let picked = picked
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
            Group {
                if style.isPlatform {
                    platformField(picked)
                } else {
                    frontendField(picked)
                }
            }
            .opacity(isDisabled ? 0.5 : 1)
            if let helper {
                HAInputHelperText(helper)
            }
        }
        .sheet(isPresented: $isPicking) {
            NavigationStack {
                HAPickerList(
                    items: items,
                    selected: value.map { [$0] } ?? [],
                    allowsCustomValue: allowsCustomValue,
                    onPick: { id in
                        onChange(id)
                        isPicking = false
                    }
                )
                .navigationTitle(label)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        CloseButton { isPicking = false }
                    }
                }
            }
            .haSoftTopEdge()
            .haSystemText()
        }
    }

    private func canClear(_ picked: HAPickerItem?) -> Bool {
        picked != nil && isClearable && !isRequired && !isDisabled
    }

    private func platformField(_ picked: HAPickerItem?) -> some View {
        HAPlatformFieldBox {
            HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                Button {
                    isPicking = true
                } label: {
                    HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                        if let icon = picked?.icon ?? (picked == nil ? placeholderIcon : nil) {
                            MaterialDesignIconsImage(icon: icon, size: 24)
                                .foregroundStyle(.secondary)
                        } else if let color = picked?.color {
                            HAColorSwatch(color)
                        }
                        HAPlatformLabeledValue(label: marked(label)) { alignment in
                            VStack(alignment: alignment, spacing: DesignSystem.Spaces.micro) {
                                Text(picked?.primary ?? (placeholder == label ? nil : placeholder) ?? "")
                                if let secondary = picked?.secondary, !secondary.isEmpty {
                                    Text(secondary)
                                        .font(.footnote)
                                }
                            }
                            .foregroundStyle(.secondary)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(isDisabled)
                if canClear(picked) {
                    HAPlatformClearButton { onChange(nil) }
                }
                HAPlatformMenuIndicator()
            }
        }
    }

    private func frontendField(_ picked: HAPickerItem?) -> some View {
        HAFormFieldBox(isFocused: isPicking) {
            HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                if let icon = picked?.icon ?? (picked == nil ? placeholderIcon : nil) {
                    MaterialDesignIconsImage(icon: icon, size: 24)
                        .foregroundStyle(HAFormLabelStyle())
                } else if let color = picked?.color {
                    HAColorSwatch(color)
                }
                VStack(alignment: .leading, spacing: 1) {
                    if let picked {
                        smallLabel
                        Text(picked.primary)
                            .haFont(.system(size: HAFormFieldMetrics.valueFontSize))
                            .haTextStyle(.primary)
                        if let secondary = picked.secondary, !secondary.isEmpty {
                            Text(secondary)
                                .haFont(.system(size: 12))
                                .haTextStyle(.secondary)
                        }
                    } else if let placeholder, placeholder != label {
                        smallLabel
                        Text(placeholder)
                            .haFont(.system(size: HAFormFieldMetrics.valueFontSize))
                            .haTextStyle(.secondary)
                    } else {
                        Text(marked(label))
                            .haFont(.system(size: HAFormFieldMetrics.valueFontSize))
                            .foregroundStyle(HAFormLabelStyle())
                    }
                }
                .lineLimit(1)
                Spacer(minLength: .zero)
                if canClear(picked) {
                    Button {
                        onChange(nil)
                    } label: {
                        MaterialDesignIconsImage(icon: .closeIcon, size: 20)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(HAFormLabelStyle())
                    .accessibilityLabel(HADesignSystemEnvironment.current.strings.clearValue)
                }
                MaterialDesignIconsImage(icon: .menuDownIcon, size: 24)
                    .foregroundStyle(HAFormLabelStyle())
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            guard !isDisabled else { return }
            isPicking = true
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(label)
        .accessibilityValue(picked?.primary ?? (placeholder == label ? nil : placeholder) ?? "")
        .accessibilityAddTraits(.isButton)
    }
}

#Preview("Platform") {
    Form {
        HAPickerField(
            label: "Entity",
            value: "light.kitchen",
            items: [HAPickerItem(id: "light.kitchen", primary: "Kitchen", secondary: "Ceiling light")],
            onChange: { _ in }
        )
        HAPickerField(label: "Area", value: nil, items: [], helper: "Where the device is.", onChange: { _ in })
    }
    .haComponentStyle(.platformRow)
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HAPickerField(
            label: "Entity",
            value: "light.kitchen",
            items: [HAPickerItem(
                id: "light.kitchen",
                primary: "Kitchen",
                secondary: "Ceiling light",
                icon: .lightbulbIcon
            )],
            onChange: { _ in }
        )
        HAPickerField(label: "Area", value: nil, items: [], helper: "Where the device is.", onChange: { _ in })
    }
    .padding()
}

extension HAPickerField: FrontendComponent {
    public static var frontendComponentName: String { "ha-picker-field" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
