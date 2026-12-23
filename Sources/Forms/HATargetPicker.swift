#if !os(watchOS)
import SwiftUI

/// What an action works on: a chip for each floor, area, label, device and entity picked, and a
/// button that adds one more, first asking which kind. The SwiftUI counterpart of the frontend's
/// `ha-target-picker`.
///
/// It draws what it is handed: the things of each kind there are to pick, and what each kind is
/// called.
public struct HATargetPicker: View {
    @State private var picking: HATargetKind?
    private let label: String?
    private let value: [HATargetKind: [String]]
    private let items: [HATargetKind: [HAPickerItem]]
    private let kindTitle: (HATargetKind) -> String
    private let helper: String?
    private let isDisabled: Bool
    private let onChange: ([HATargetKind: [String]]) -> Void

    /// - Parameters:
    ///   - value: The ids picked, by kind.
    ///   - items: What there is to pick, by kind. A kind with nothing to pick is not offered.
    ///   - kindTitle: What a kind is called, in the menu that adds one.
    public init(
        label: String?,
        value: [HATargetKind: [String]],
        items: [HATargetKind: [HAPickerItem]],
        kindTitle: @escaping (HATargetKind) -> String,
        helper: String? = nil,
        isDisabled: Bool = false,
        onChange: @escaping ([HATargetKind: [String]]) -> Void
    ) {
        self.label = label
        self.value = value
        self.items = items
        self.kindTitle = kindTitle
        self.helper = helper
        self.isDisabled = isDisabled
        self.onChange = onChange
    }

    private func removing(_ id: String, of kind: HATargetKind) -> [HATargetKind: [String]] {
        var changed = value
        changed[kind] = (changed[kind] ?? []).filter { $0 != id }
        if changed[kind]?.isEmpty == true {
            changed[kind] = nil
        }
        return changed
    }

    public var body: some View {
        let strings = HADesignSystemEnvironment.current.strings
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            if let label {
                Text(label)
                    .haFont(.system(size: 14))
                    .haTextStyle(.primary)
            }
            FlowLayout(spacing: DesignSystem.Spaces.one) {
                ForEach(HATargetKind.allCases, id: \.self) { kind in
                    ForEach(value[kind] ?? [], id: \.self) { id in
                        let item = items[kind]?.first { $0.id == id }
                        HAInputChip(item?.primary ?? id, icon: item?.icon ?? kind.icon, onRemove: isDisabled ? nil : {
                            onChange(removing(id, of: kind))
                        })
                    }
                }
                Menu {
                    ForEach(HATargetKind.allCases.filter { items[$0]?.isEmpty == false }, id: \.self) { kind in
                        Button {
                            picking = kind
                        } label: {
                            Text(kindTitle(kind))
                        }
                    }
                } label: {
                    HAAddChipButton(strings.add, icon: .plusIcon) {}
                        .allowsHitTesting(false)
                }
                .disabled(isDisabled)
            }
            if let helper {
                HAInputHelperText(helper)
            }
        }
        .sheet(item: Binding(get: { picking.map(PickingKind.init) }, set: { picking = $0?.kind })) { picking in
            NavigationStack {
                HAPickerList(
                    items: (items[picking.kind] ?? []).filter { !(value[picking.kind] ?? []).contains($0.id) },
                    onPick: { id in
                        var changed = value
                        changed[picking.kind, default: []].append(id)
                        onChange(changed)
                        self.picking = nil
                    }
                )
                .navigationTitle(kindTitle(picking.kind))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(strings.done) {
                            self.picking = nil
                        }
                    }
                }
            }
            .haSystemText()
        }
    }

    /// The kind being picked, as the sheet that picks it is presented by.
    private struct PickingKind: Identifiable {
        let kind: HATargetKind
        var id: String { kind.rawValue }
    }
}

#Preview {
    HATargetPicker(
        label: "Targets",
        value: [.area: ["kitchen"], .entity: ["light.desk"]],
        items: [
            .area: [HAPickerItem(id: "kitchen", primary: "Kitchen", icon: .stoveIcon)],
            .entity: [HAPickerItem(id: "light.desk", primary: "Desk lamp", icon: .deskLampIcon)],
        ],
        kindTitle: { $0.rawValue.capitalized },
        onChange: { _ in }
    )
    .padding()
}

extension HATargetPicker: FrontendComponent {
    public static var frontendComponentName: String { "ha-target-picker" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
