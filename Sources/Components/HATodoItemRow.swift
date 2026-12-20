#if !os(watchOS)
import HAIconicKit
import SFSafeSymbols
import SwiftUI

/// One item of a to-do list: a round tick to finish it, then what it is, its description and when it
/// is due, in the warning colour once it is late.
///
/// The tick sits centred on the summary's first line, the text runs in one column beside it, and a
/// list's separators start where that column does. The row pads itself vertically only: whatever
/// lists it insets it by ``horizontalPadding`` on both sides.
///
/// Frontend counterpart: the row `hui-todo-list-card` draws for each item, an `ha-list-item-option`
/// with an `ha-checkbox` at its start and the item's column as its headline.
public struct HATodoItemRow: View {
    /// `--ha-checkbox-size`.
    public static let checkboxSize: CGFloat = 20
    /// `--ha-row-item-gap`, between the tick and the text.
    public static let spacing: CGFloat = DesignSystem.Spaces.two
    /// `--ha-row-item-padding-inline`, which the card sets to `--ha-space-5`.
    public static let horizontalPadding: CGFloat = 20

    /// `--ha-row-item-padding-block`. With a line of text between them, a row is always taller than
    /// the card's `--ha-row-item-min-height` of 40.
    private static let verticalPadding: CGFloat = DesignSystem.Spaces.oneAndHalf
    /// `.multiline .column`'s margin, added above and below an item with more than its summary.
    private static let multilineMargin: CGFloat = DesignSystem.Spaces.one
    /// How far the tick's tap area reaches past the tick on each side, without taking room.
    private static let tickHitOutset: CGFloat = DesignSystem.Spaces.oneAndMicro

    @ScaledMetric(relativeTo: .body) private var checkboxSize = Self.checkboxSize
    /// `.due ha-svg-icon`'s `--mdc-icon-size`.
    @ScaledMetric(relativeTo: .subheadline) private var dueIconSize: CGFloat = 14

    private let summary: String
    private let description: String?
    private let due: String?
    private let isOverdue: Bool
    private let isCompleted: Bool
    private let onToggle: (() -> Void)?

    /// - Parameters:
    ///   - due: When it is due, already written out ("Today", a date, a date and time).
    ///   - isOverdue: Draws `due` in the warning colour, unless the item is completed.
    ///   - onToggle: Ticks it off or back on; `nil` where the list cannot change its items, which
    ///     dims the tick.
    public init(
        summary: String,
        description: String? = nil,
        due: String? = nil,
        isOverdue: Bool = false,
        isCompleted: Bool = false,
        onToggle: (() -> Void)? = nil
    ) {
        self.summary = summary
        self.description = description.flatMap { $0.isEmpty ? nil : $0 }
        self.due = due
        self.isOverdue = isOverdue
        self.isCompleted = isCompleted
        self.onToggle = onToggle
    }

    public var body: some View {
        let isMultiline = description != nil || due != nil
        HStack(alignment: .top, spacing: Self.spacing) {
            // One line of the summary's height, so the tick is centred on that line at any text size.
            Text(verbatim: " ")
                .font(.body)
                .hidden()
                .frame(width: checkboxSize)
                .overlay { tick }
            VStack(alignment: .leading, spacing: .zero) {
                Text(summary)
                    .font(.body)
                    .strikethrough(isCompleted)
                    .foregroundStyle(isCompleted ? Color.secondary : Color(uiColor: .label))
                if let description {
                    Text(description)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(3)
                }
                if let due {
                    // `.due`: the clock and the words centred on each other, 4 apart.
                    HStack(spacing: DesignSystem.Spaces.half) {
                        MaterialDesignIconsImage(icon: .clockIcon, size: dueIconSize)
                        Text(due)
                    }
                    .font(.subheadline)
                    .foregroundStyle(isOverdue && !isCompleted ? Color.haWarningColor : .secondary)
                }
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .alignmentGuide(.listRowSeparatorLeading) { $0[.leading] }
        }
        .padding(.vertical, Self.verticalPadding + (isMultiline ? Self.multilineMargin : .zero))
    }

    private var tick: some View {
        Button {
            onToggle?()
        } label: {
            Image(systemSymbol: isCompleted ? .checkmarkCircleFill : .circle)
                .resizable()
                .scaledToFit()
                .frame(width: checkboxSize, height: checkboxSize)
                .foregroundStyle(isCompleted ? Color.haPrimary : Color(uiColor: .tertiaryLabel))
                .padding(Self.tickHitOutset)
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .padding(-Self.tickHitOutset)
        .disabled(onToggle == nil)
        .accessibilityLabel(Text(summary))
        .accessibilityAddTraits(isCompleted ? .isSelected : [])
    }
}

#Preview {
    List {
        HATodoItemRow(summary: "Milk", onToggle: {})
        HATodoItemRow(
            summary: "Take out the bins",
            description: "Paper and plastic this week",
            due: "Dec 21, 2026",
            onToggle: {}
        )
        HATodoItemRow(summary: "Water the monstera", due: "Dec 20, 2026, 6:00 PM", isOverdue: true, onToggle: {})
        HATodoItemRow(summary: "Vacuum the stairs", isCompleted: true, onToggle: {})
    }
    .listStyle(.insetGrouped)
}

extension HATodoItemRow: FrontendComponent {
    public static var frontendComponentName: String { "ha-list-item-option" }
    public static var frontendComponentVersion: String { "2026-12-20" }
}

#endif
