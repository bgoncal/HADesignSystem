#if !os(watchOS)
import SwiftUI

/// A field that holds several things picked from a list: its label, a chip for each thing picked
/// with a control that takes it back out, and a button that adds one more from the list. The
/// SwiftUI counterpart of the frontend's `ha-generic-picker` as a selector that takes more than one
/// value draws it, its chips in an `ha-chip-set`.
///
/// In the system's look (``HAComponentStyle``) each thing picked is a row, and the last one adds.
public struct HAMultiPickerField: View {
    @Environment(\.haComponentStyle) private var style
    @State private var isPicking = false
    @State private var listID = UUID().uuidString
    private let label: String?
    private let values: [String]
    private let items: [HAPickerItem]
    private let helper: String?
    private let allowsCustomValue: Bool
    private let allowsReordering: Bool
    private let isDisabled: Bool
    private let onChange: ([String]) -> Void

    /// - Parameters:
    ///   - values: The ids picked, in the order they were. One the items do not hold is shown as
    ///     it is.
    ///   - allowsReordering: Lets a chip be dragged onto another, to come before it.
    ///   - onChange: Called with every id picked, after one was added or taken out.
    public init(
        label: String?,
        values: [String],
        items: [HAPickerItem],
        helper: String? = nil,
        allowsCustomValue: Bool = false,
        allowsReordering: Bool = false,
        isDisabled: Bool = false,
        onChange: @escaping ([String]) -> Void
    ) {
        self.label = label
        self.values = values
        self.items = items
        self.helper = helper
        self.allowsCustomValue = allowsCustomValue
        self.allowsReordering = allowsReordering
        self.isDisabled = isDisabled
        self.onChange = onChange
    }

    public var body: some View {
        if style.isPlatform {
            platformField
        } else {
            frontendField
                .sheet(isPresented: $isPicking) { list }
        }
    }

    private var platformField: some View {
        HAPlatformRows(label: label, helper: helper) {
            ForEach(values, id: \.self) { value in
                if style == .platform, canReorder {
                    pickedRow(value)
                        .haReorderable(values, value: value, listID: listID, onChange: onChange)
                } else {
                    pickedRow(value)
                }
            }
            .onMove(perform: canReorder ? { from, to in
                var moved = values
                moved.move(fromOffsets: from, toOffset: to)
                onChange(moved)
            } : nil)
            Button {
                isPicking = true
            } label: {
                HAPlatformAddLabel(title: HADesignSystemEnvironment.current.strings.add)
            }
            .buttonStyle(.plain)
            .disabled(isDisabled)
            // On the one row there always is: a form would give each of several rows its own.
            .sheet(isPresented: $isPicking) { list }
        }
        .opacity(isDisabled ? 0.5 : 1)
    }

    private var canReorder: Bool {
        allowsReordering && !isDisabled
    }

    private func pickedRow(_ value: String) -> some View {
        let item = items.first { $0.id == value }
        return HAPlatformPickedRow(
            title: item?.primary ?? value,
            detail: item?.secondary,
            icon: item?.icon,
            onRemove: isDisabled ? nil : { onChange(values.filter { $0 != value }) }
        )
    }

    private var frontendField: some View {
        let strings = HADesignSystemEnvironment.current.strings
        return VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            if let label {
                Text(label)
                    .haFont(.system(size: 14))
                    .haTextStyle(.primary)
            }
            FlowLayout(spacing: DesignSystem.Spaces.one) {
                ForEach(values, id: \.self) { value in
                    if canReorder {
                        chip(value)
                            .haReorderable(values, value: value, listID: listID, onChange: onChange)
                    } else {
                        chip(value)
                    }
                }
                HAAddChipButton(strings.add, icon: .plusIcon) {
                    isPicking = true
                }
                .disabled(isDisabled)
            }
            if let helper {
                HAInputHelperText(helper)
            }
        }
    }

    private var list: some View {
        NavigationStack {
            HAPickerList(
                items: items.filter { !values.contains($0.id) },
                allowsCustomValue: allowsCustomValue,
                onPick: { id in
                    onChange(values + [id])
                    isPicking = false
                }
            )
            .navigationTitle(label ?? HADesignSystemEnvironment.current.strings.add)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton()
                }
            }
        }
        .haSoftTopEdge()
        .haSystemText()
    }

    private func chip(_ value: String) -> some View {
        let item = items.first { $0.id == value }
        return HAInputChip(item?.primary ?? value, icon: item?.icon, onRemove: isDisabled ? nil : {
            onChange(values.filter { $0 != value })
        })
    }
}

#Preview("Platform") {
    Form {
        HAMultiPickerField(
            label: "Lights",
            values: ["light.kitchen"],
            items: [HAPickerItem(id: "light.kitchen", primary: "Kitchen", icon: .lightbulbIcon)],
            onChange: { _ in }
        )
    }
    .haComponentStyle(.platformRow)
}

#Preview {
    HAMultiPickerField(
        label: "Lights",
        values: ["light.kitchen", "light.desk"],
        items: [
            HAPickerItem(id: "light.kitchen", primary: "Kitchen", icon: .lightbulbIcon),
            HAPickerItem(id: "light.desk", primary: "Desk lamp", icon: .deskLampIcon),
            HAPickerItem(id: "light.porch", primary: "Porch", icon: .lightbulbIcon),
        ],
        onChange: { _ in }
    )
    .padding()
}

extension HAMultiPickerField: FrontendComponent {
    public static var frontendComponentName: String { "ha-generic-picker" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
