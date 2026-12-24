#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// A choice among a few named options, in the box the frontend's forms give a field: the label
/// over the option chosen, and an arrow that opens the list. The SwiftUI counterpart of
/// `ha-select`; the list itself is the system's menu.
public struct HASelect<ID: Hashable>: View {
    @Environment(\.haComponentStyle) private var style
    private let label: String
    private let options: [HASelectOption<ID>]
    private let icon: MaterialDesignIcons?
    @Binding private var selection: ID

    /// - Parameter icon: A glyph ahead of the label, for a choice that has one to show.
    public init(
        label: String,
        options: [HASelectOption<ID>],
        selection: Binding<ID>,
        icon: MaterialDesignIcons? = nil
    ) {
        self.label = label
        self.options = options
        _selection = selection
        self.icon = icon
    }

    private var selectedTitle: String? {
        options.first { $0.id == selection }?.title
    }

    public var body: some View {
        Menu {
            Picker(label, selection: $selection) {
                ForEach(options) { option in
                    Text(option.title).tag(option.id)
                }
            }
        } label: {
            if style.isPlatform {
                platformField
            } else {
                frontendField
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityValue(selectedTitle ?? "")
    }

    private var platformField: some View {
        HAPlatformFieldBox {
            HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                if let icon {
                    MaterialDesignIconsImage(icon: icon, size: 24)
                        .foregroundStyle(.secondary)
                }
                HAPlatformLabeledValue(label: label) { _ in
                    Text(selectedTitle ?? "")
                        .foregroundStyle(.secondary)
                }
                HAPlatformMenuIndicator()
            }
            .contentShape(Rectangle())
        }
    }

    private var frontendField: some View {
        HAFormFieldBox {
            HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                if let icon {
                    MaterialDesignIconsImage(icon: icon, size: 24)
                        .foregroundStyle(HAFormLabelStyle())
                }
                ZStack(alignment: .topLeading) {
                    Text(label)
                        .haFont(.system(
                            size: selectedTitle == nil
                                ? HAFormFieldMetrics.valueFontSize
                                : HAFormFieldMetrics.labelFontSize
                        ))
                        .foregroundStyle(HAFormLabelStyle())
                        .frame(maxHeight: .infinity, alignment: selectedTitle == nil ? .center : .top)
                        .padding(.top, selectedTitle == nil ? .zero : HAFormFieldMetrics.labelTop)
                    if let selectedTitle {
                        Text(selectedTitle)
                            .haFont(.system(size: HAFormFieldMetrics.valueFontSize))
                            .haTextStyle(.primary)
                            .padding(.top, HAFormFieldMetrics.valueTop)
                    }
                }
                .lineLimit(1)
                Spacer(minLength: .zero)
                MaterialDesignIconsImage(icon: .menuDownIcon, size: 24)
                    .foregroundStyle(HAFormLabelStyle())
            }
        }
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HASelect(
            label: "Show as",
            options: [HASelectOption(id: "door", title: "Door"), HASelectOption(id: "window", title: "Window")],
            selection: .constant("door")
        )
        HASelect(
            label: "Area",
            options: [HASelectOption(id: "kitchen", title: "Kitchen")],
            selection: .constant(""),
            icon: .textureBoxIcon
        )
    }
    .padding()
}

extension HASelect: FrontendComponent {
    public static var frontendComponentName: String { "ha-select" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
