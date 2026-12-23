#if !os(watchOS)
import SFSafeSymbols
import SwiftUI

/// The list a picker opens: a search field over the items it offers, each with its icon, its name
/// and what is said under it, the ones already picked ticked. The SwiftUI counterpart of the
/// frontend's `ha-picker-combo-box`, under the system's bar.
///
/// It draws what it is handed and finds in it; where the items come from is the caller's.
public struct HAPickerList: View {
    @State private var query = ""
    private let items: [HAPickerItem]
    private let selected: Set<String>
    private let allowsCustomValue: Bool
    private let onPick: (String) -> Void

    /// - Parameters:
    ///   - selected: The ids of the items already picked, which are ticked.
    ///   - allowsCustomValue: Offers what was typed as a value of its own when no item is it.
    ///   - onPick: Called with the id of the item picked, or with what was typed.
    public init(
        items: [HAPickerItem],
        selected: Set<String> = [],
        allowsCustomValue: Bool = false,
        onPick: @escaping (String) -> Void
    ) {
        self.items = items
        self.selected = selected
        self.allowsCustomValue = allowsCustomValue
        self.onPick = onPick
    }

    public var body: some View {
        let strings = HADesignSystemEnvironment.current.strings
        let found = HAPickerItem.search(items, for: query)
        let custom = query.trimmingCharacters(in: .whitespaces)
        List {
            if allowsCustomValue, !custom.isEmpty, !items.contains(where: { $0.id == custom }) {
                Button {
                    onPick(custom)
                } label: {
                    Label(String(format: strings.useCustomValue, custom), systemSymbol: .plus)
                }
            }
            if found.isEmpty, !(allowsCustomValue && !custom.isEmpty) {
                Text(strings.noMatchingItems)
                    .haTextStyle(.secondary)
            }
            ForEach(HAPickerItem.sections(of: found), id: \.title) { section in
                if let title = section.title {
                    Section(title) {
                        rows(section.items)
                    }
                } else {
                    rows(section.items)
                }
            }
        }
        .listStyle(.plain)
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: strings.search)
        .autocorrectionDisabled()
        .textInputAutocapitalization(.never)
    }

    private func rows(_ items: [HAPickerItem]) -> some View {
        ForEach(items) { item in
            Button {
                onPick(item.id)
            } label: {
                HStack(spacing: DesignSystem.Spaces.two) {
                    if let icon = item.icon {
                        MaterialDesignIconsImage(icon: icon, size: 24)
                            .foregroundStyle(HAFormLabelStyle())
                    } else if let color = item.color {
                        HAColorSwatch(color)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.primary)
                            .haTextStyle(.primary)
                        if let secondary = item.secondary, !secondary.isEmpty {
                            Text(secondary)
                                .haFont(.subheadline)
                                .haTextStyle(.secondary)
                        }
                    }
                    .lineLimit(2)
                    Spacer(minLength: .zero)
                    if selected.contains(item.id) {
                        Image(systemSymbol: .checkmark)
                            .foregroundStyle(Color.haPrimary)
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }
}

#Preview {
    NavigationStack {
        HAPickerList(
            items: [
                HAPickerItem(id: "light.kitchen", primary: "Kitchen", secondary: "Ceiling light", icon: .lightbulbIcon),
                HAPickerItem(id: "light.desk", primary: "Desk lamp", secondary: "Office", icon: .deskLampIcon),
                HAPickerItem(id: "switch.fan", primary: "Fan", secondary: "Bedroom", icon: .fanIcon),
            ],
            selected: ["light.desk"],
            onPick: { _ in }
        )
        .navigationTitle("Entity")
        .navigationBarTitleDisplayMode(.inline)
    }
}

extension HAPickerList: FrontendComponent {
    public static var frontendComponentName: String { "ha-picker-combo-box" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
