#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// A field that holds an icon's name: the icon in front of its name in the field's box, and a
/// searchable list of every icon of the font to pick another from. The SwiftUI counterpart of the
/// frontend's `ha-icon-picker`.
///
/// Names are written as the frontend writes them, `mdi:` and the icon's name with dashes:
/// `mdi:lightbulb-outline`.
public struct HAIconPicker: View {
    private let label: String
    private let value: String?
    private let helper: String?
    private let placeholder: String?
    private let fallbackIcon: MaterialDesignIcons?
    private let isRequired: Bool
    private let isDisabled: Bool
    private let onChange: (String?) -> Void

    /// - Parameter fallbackIcon: The icon shown in front of the field while no name is held: the
    ///   one the thing is drawn with when it has no icon of its own.
    public init(
        label: String,
        value: String?,
        helper: String? = nil,
        placeholder: String? = nil,
        fallbackIcon: MaterialDesignIcons? = nil,
        isRequired: Bool = false,
        isDisabled: Bool = false,
        onChange: @escaping (String?) -> Void
    ) {
        self.label = label
        self.value = value
        self.helper = helper
        self.placeholder = placeholder
        self.fallbackIcon = fallbackIcon
        self.isRequired = isRequired
        self.isDisabled = isDisabled
        self.onChange = onChange
    }

    /// How the frontend names an icon of the font: `mdi:eye-off` for `eye_off`.
    public static func name(of icon: MaterialDesignIcons) -> String {
        "mdi:" + icon.name.replacingOccurrences(of: "_", with: "-")
    }

    /// The icon of the font a name of the frontend's is, when the font has it.
    public static func icon(named name: String) -> MaterialDesignIcons? {
        guard name.hasPrefix("mdi:") else {
            return nil
        }
        let fontName = name.dropFirst(4).replacingOccurrences(of: "-", with: "_")
        let icon = MaterialDesignIcons(named: fontName, fallback: .helpIcon)
        return icon.name == fontName.lowercased() ? icon : nil
    }

    /// Every icon of the font, as items to pick, built once.
    private static let allItems: [HAPickerItem] = MaterialDesignIcons.allCases.map { icon in
        HAPickerItem(id: name(of: icon), primary: name(of: icon), icon: icon)
    }

    public var body: some View {
        let items: [HAPickerItem] = if let value, !value.isEmpty, Self.icon(named: value) == nil {
            [HAPickerItem(id: value, primary: value)] + Self.allItems
        } else {
            Self.allItems
        }
        HAPickerField(
            label: label,
            value: value,
            items: items,
            helper: helper,
            placeholder: placeholder,
            placeholderIcon: fallbackIcon,
            allowsCustomValue: true,
            isRequired: isRequired,
            isDisabled: isDisabled,
            onChange: onChange
        )
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HAIconPicker(label: "Icon", value: "mdi:lightbulb-outline", onChange: { _ in })
        HAIconPicker(label: "Icon", value: nil, placeholder: "mdi:fan", onChange: { _ in })
        HAIconPicker(label: "Icon", value: nil, fallbackIcon: .lightbulbIcon, onChange: { _ in })
    }
    .padding()
}

extension HAIconPicker: FrontendComponent {
    public static var frontendComponentName: String { "ha-icon-picker" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
