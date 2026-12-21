#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// A to-do list on a card: a field to add an item, then the items in sections (to do, with no
/// status, completed), each under a heading with a menu of what acts on it. The SwiftUI counterpart
/// of the frontend's `hui-todo-list-card`.
public struct HATodoListCard: View {
    @Environment(\.locale) private var locale
    @Environment(\.timeZone) private var timeZone
    /// The plus button at the end of the add field: `--ha-icon-button-size: 32px`.
    private static let addButtonSize: CGFloat = 32

    private let title: String?
    private let addField: HATodoListAddField?
    private let sections: [HATodoListSection]
    private let emptyText: String?

    /// - Parameters:
    ///   - addField: The field that adds an item; `nil` where the list takes no new ones, or the
    ///     card hides it.
    ///   - sections: The groups of items, in order. One with no rows is not drawn.
    ///   - emptyText: What is written when nothing is left to do ("No unchecked items"), above the
    ///     sections still drawn.
    public init(
        title: String? = nil,
        addField: HATodoListAddField? = nil,
        sections: [HATodoListSection],
        emptyText: String? = nil
    ) {
        self.title = title
        self.addField = addField
        self.sections = sections
        self.emptyText = emptyText
    }

    /// The items to do, then the done ones, with no headings: a list to tick off and nothing else.
    public init(
        title: String? = nil,
        items: [HATodoItem],
        hidesCompleted: Bool = false,
        onToggle: ((HATodoItem) -> Void)? = nil
    ) {
        self.init(title: title, sections: [])
        self.items = (items, hidesCompleted, onToggle)
    }

    /// The items of the plain list, written out once the environment's locale and zone are known: a
    /// due date stored at midnight UTC is a different calendar day either side of it, so the
    /// process zone would show the wrong day and make snapshots machine-dependent.
    private var items: ([HATodoItem], hidesCompleted: Bool, onToggle: ((HATodoItem) -> Void)?)?

    private var allSections: [HATodoListSection] {
        guard let (items, hidesCompleted, onToggle) = items else {
            return sections
        }
        let style = Date.FormatStyle(locale: locale, timeZone: timeZone).day().month(.abbreviated)
        let rows: ([HATodoItem]) -> [HATodoListRow] = { items in
            items.map { item in
                HATodoListRow(
                    id: item.id,
                    summary: item.summary,
                    description: item.description,
                    due: item.dueDate?.formatted(style),
                    isCompleted: item.isCompleted,
                    onToggle: onToggle.map { toggle in { toggle(item) } },
                    onTap: onToggle.map { toggle in { toggle(item) } }
                )
            }
        }
        return [
            HATodoListSection(id: "unchecked", title: nil, rows: rows(items.filter { !$0.isCompleted })),
            HATodoListSection(
                id: "checked",
                title: nil,
                rows: hidesCompleted ? [] : rows(items.filter(\.isCompleted))
            ),
        ]
    }

    private var drawnSections: [HATodoListSection] {
        allSections.filter { !$0.rows.isEmpty }
    }

    public var body: some View {
        HACard(header: title) {
            VStack(alignment: .leading, spacing: .zero) {
                if let addField {
                    addRow(addField)
                }
                if let emptyText {
                    // `.empty`: `--ha-space-4` above and below, `--ha-space-8` either side.
                    Text(emptyText)
                        .font(DesignSystem.Font.body)
                        .padding(.vertical, DesignSystem.Spaces.two)
                        .padding(.horizontal, DesignSystem.Spaces.four)
                }
                ForEach(Array(drawnSections.enumerated()), id: \.element.id) { index, section in
                    if index > 0 || emptyText != nil {
                        // `.divider`: a hairline 10 from what is either side.
                        Rectangle()
                            .fill(Color.haDivider)
                            .frame(height: DesignSystem.Border.Width.default)
                            .padding(.vertical, 10)
                    }
                    if let title = section.title {
                        header(title, actions: section.actions)
                    }
                    ForEach(section.rows) { row in
                        itemRow(row)
                    }
                }
            }
            .padding(.top, title == nil && addField == nil ? DesignSystem.Spaces.one : .zero)
            .padding(.bottom, DesignSystem.Spaces.one)
        }
    }

    /// `.addRow`: the field, `--ha-space-4` from the card's top and sides.
    private func addRow(_ field: HATodoListAddField) -> some View {
        HAInput(label: field.placeholder, text: field.text) {
            Button(action: field.onAdd) {
                MaterialDesignIconsImage(icon: .plusIcon, size: 24)
                    .frame(width: Self.addButtonSize, height: Self.addButtonSize)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(field.placeholder))
        }
        .submitLabel(.done)
        .onSubmit(field.onAdd)
        .disabled(field.isDisabled)
        .padding([.top, .horizontal], DesignSystem.Spaces.two)
    }

    /// `.header`: the section's name in the text's size, medium weight, and its menu at the end.
    private func header(_ title: String, actions: [HATodoListAction]) -> some View {
        HStack(spacing: DesignSystem.Spaces.one) {
            Text(title)
                .font(DesignSystem.Font.body.weight(.medium))
                .foregroundStyle(Color(uiColor: .label))
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: .zero)
            if !actions.isEmpty {
                Menu {
                    ForEach(actions) { action in
                        Button(role: action.isDestructive ? .destructive : nil, action: action.action) {
                            Label {
                                Text(action.title)
                            } icon: {
                                MaterialDesignIconsImage(icon: action.icon, size: 24)
                            }
                        }
                    }
                } label: {
                    MaterialDesignIconsImage(icon: .dotsVerticalIcon, size: 24)
                        .foregroundStyle(Color.haOnNeutralQuiet)
                        .frame(width: 48, height: 48)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(Text(HADesignSystemEnvironment.current.strings.moreInformation))
            }
        }
        // The menu's 48 points make the heading's height; with none, the text sits as high.
        .frame(minHeight: 48)
        .padding(.leading, DesignSystem.Spaces.two)
        .padding(.trailing, actions.isEmpty ? DesignSystem.Spaces.two : .zero)
        .padding(.top, DesignSystem.Spaces.one)
    }

    private func itemRow(_ row: HATodoListRow) -> some View {
        HStack(spacing: DesignSystem.Spaces.one) {
            HATodoItemRow(
                summary: row.summary,
                description: row.description,
                due: row.due,
                isOverdue: row.isOverdue,
                isCompleted: row.isCompleted,
                onToggle: row.onToggle
            )
            if let onDelete = row.onDelete {
                Button(action: onDelete) {
                    MaterialDesignIconsImage(icon: .deleteIcon, size: 24)
                        .foregroundStyle(Color.haOnNeutralQuiet)
                        .frame(width: 40, height: 40)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, HATodoItemRow.horizontalPadding)
        .contentShape(Rectangle())
        .onTapGesture { row.onTap?() }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(row.isCompleted ? .isSelected : [])
        .accessibilityAddTraits(row.onTap == nil ? [] : .isButton)
    }
}

/// 2026-09-01, pinned so the due date records the same way every run.
private let sampleDueDate = Date(timeIntervalSince1970: 1_788_220_800)

private let sampleTodoItems = [
    HATodoItem(id: "1", summary: "Buy milk", dueDate: sampleDueDate),
    HATodoItem(id: "2", summary: "Change the filter", description: "Under the sink"),
    HATodoItem(id: "3", summary: "Water the plants", isCompleted: true),
]

#Preview {
    ScrollView {
        VStack(spacing: DesignSystem.Spaces.two) {
            HATodoListCard(
                title: "Shopping",
                addField: HATodoListAddField(placeholder: "Add item", text: .constant("")) {},
                sections: [
                    HATodoListSection(id: "unchecked", title: "Active", rows: [
                        HATodoListRow(id: "1", summary: "Buy milk", due: "Today", onToggle: {}),
                        HATodoListRow(id: "2", summary: "Change the filter", due: "2 days ago", isOverdue: true),
                    ]),
                    HATodoListSection(
                        id: "checked",
                        title: "Completed",
                        rows: [HATodoListRow(id: "3", summary: "Water the plants", isCompleted: true, onToggle: {})],
                        actions: [HATodoListAction(
                            id: "clear",
                            title: "Clear items",
                            icon: .deleteSweepIcon,
                            isDestructive: true
                        ) {}]
                    ),
                ]
            )
            HATodoListCard(items: sampleTodoItems, hidesCompleted: true)
        }
        .padding()
    }
    .background(Color.haNeutralQuietFill)
}

extension HATodoListCard: FrontendComponent {
    public static var frontendComponentName: String { "hui-todo-list-card" }
    public static var frontendComponentVersion: String { "2026-12-21" }
}

#endif
