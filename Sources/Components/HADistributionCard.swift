#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// How a total splits between its sources, as a bar with a legend. The SwiftUI counterpart of the
/// frontend's `hui-distribution-card`.
///
/// The bar is ``HASegmentedBar``: every source with more than nothing, in proportion. The legend
/// under it lists every source: its colour, its name and its amount. A tap on a source in the
/// legend leaves it out of the bar, and of the total, which is what lets the smaller ones be
/// compared next to a large one; a source at nothing is dimmed and cannot be. The legend folds to
/// its first rows behind a "More" chip, as the frontend's does.
public struct HADistributionCard: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var legendWidth: CGFloat = .zero

    private let title: String?
    private let segments: [HABarSegment]
    private let emptyMessage: String?
    private let noDataMessage: String?
    private let hiddenSegmentIDs: Set<String>
    private let isExpanded: Bool
    private let moreLabel: (Int) -> String
    private let lessLabel: String
    private let onToggleExpanded: (() -> Void)?
    private let onLegendTap: ((HABarSegment) -> Void)?
    private let onSegmentTap: ((HABarSegment) -> Void)?

    /// - Parameters:
    ///   - segments: every source, in order. One at nothing or less is in the legend only.
    ///   - emptyMessage: said with a chart icon when there are no sources at all.
    ///   - noDataMessage: said in place of the bar when every source is hidden or at nothing.
    ///   - hiddenSegmentIDs: the sources left out of the bar. The caller owns this, so it decides
    ///     what tapping a legend entry does.
    ///   - isExpanded: whether the whole legend is shown.
    ///   - moreLabel: the chip that unfolds the legend, given how many sources it shows more.
    ///   - lessLabel: the chip that folds it again.
    ///   - onSegmentTap: a tap on a source's part of the bar, which the frontend answers with the
    ///     entity's details.
    public init(
        title: String? = nil,
        segments: [HABarSegment],
        emptyMessage: String? = nil,
        noDataMessage: String? = nil,
        hiddenSegmentIDs: Set<String> = [],
        isExpanded: Bool = false,
        moreLabel: @escaping (Int) -> String = { "More (\($0))" },
        lessLabel: String = "Less",
        onToggleExpanded: (() -> Void)? = nil,
        onLegendTap: ((HABarSegment) -> Void)? = nil,
        onSegmentTap: ((HABarSegment) -> Void)? = nil
    ) {
        self.title = title
        self.segments = segments
        self.emptyMessage = emptyMessage
        self.noDataMessage = noDataMessage
        self.hiddenSegmentIDs = hiddenSegmentIDs
        self.isExpanded = isExpanded
        self.moreLabel = moreLabel
        self.lessLabel = lessLabel
        self.onToggleExpanded = onToggleExpanded
        self.onLegendTap = onLegendTap
        self.onSegmentTap = onSegmentTap
    }

    /// The legend's text: `--ha-font-size-s`.
    private static let fontSize: CGFloat = 12
    private static let bulletSize: CGFloat = 12
    /// Between two items of the legend: `--ha-space-3`.
    private static let itemGap = DesignSystem.Spaces.oneAndHalf

    /// The sources the bar draws: those with more than nothing.
    private var barSegments: [HABarSegment] {
        segments.filter { $0.value > 0 }
    }

    public var body: some View {
        HACard(header: title) {
            VStack(alignment: .leading, spacing: .zero) {
                if segments.isEmpty {
                    emptyState
                } else {
                    if barSegments.allSatisfy({ hiddenSegmentIDs.contains($0.id) }) {
                        Text(noDataMessage ?? "")
                            .font(DesignSystem.Font.body)
                            .foregroundStyle(Color(uiColor: .secondaryLabel))
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, DesignSystem.Spaces.two)
                    } else {
                        HASegmentedBar(
                            segments: barSegments,
                            showsLegend: false,
                            hiddenSegmentIDs: hiddenSegmentIDs,
                            onSegmentTap: onSegmentTap
                        )
                    }
                    legend
                        .padding(.top, Self.itemGap)
                }
            }
            // `.card-content`: 16 points, 8 on a phone.
            .padding(horizontalSizeClass == .compact ? DesignSystem.Spaces.one : DesignSystem.Spaces.two)
        }
    }

    /// How many sources the folded legend shows.
    private var fit: Int {
        guard legendWidth > 0 else {
            return segments.count
        }
        let font = UIFont.systemFont(ofSize: Self.fontSize)
        func width(_ text: String) -> CGFloat {
            ceil((text as NSString).size(withAttributes: [.font: font]).width)
        }
        let widths = segments.map { segment in
            Self.bulletSize + DesignSystem.Spaces.half + width(segment.label ?? "")
                + (segment.formattedValue.map { DesignSystem.Spaces.one + width($0) } ?? 0)
        }
        // The chip: its label, its chevron and its sides.
        let moreWidth = width(moreLabel(segments.count)) + 18 + 3 * DesignSystem.Spaces.one
        return HALegendFit.fit(
            widths: widths,
            moreWidth: moreWidth,
            rowWidth: legendWidth,
            gap: Self.itemGap,
            maxRows: HALegendFit.maxRows(forWidth: legendWidth)
        )
    }

    private var legend: some View {
        let fit = fit
        let shown = isExpanded ? segments : Array(segments.prefix(fit))
        return FlowLayout(spacing: Self.itemGap) {
            ForEach(shown) { segment in
                legendItem(segment)
            }
            if fit < segments.count, let onToggleExpanded {
                HAAssistChip(
                    isExpanded ? lessLabel : moreLabel(segments.count - fit),
                    trailingIcon: isExpanded ? .chevronUpIcon : .chevronDownIcon,
                    filled: true,
                    action: onToggleExpanded
                )
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onGeometryChange(for: CGFloat.self, of: \.size.width) { legendWidth = $0 }
    }

    /// A source: dimmed and struck through once hidden, dimmed and still at nothing.
    private func legendItem(_ segment: HABarSegment) -> some View {
        let isHidden = hiddenSegmentIDs.contains(segment.id)
        let isDisabled = segment.value <= 0
        return HStack(spacing: DesignSystem.Spaces.half) {
            Circle()
                .fill(segment.color)
                .frame(width: Self.bulletSize, height: Self.bulletSize)
            Text(segment.label ?? "")
                .foregroundStyle(Color(uiColor: .label))
                .strikethrough(isHidden)
                .lineLimit(1)
            if let value = segment.formattedValue {
                Text(value)
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
                    .lineLimit(1)
                    .padding(.leading, DesignSystem.Spaces.half)
            }
        }
        .font(.system(size: Self.fontSize))
        .opacity(isHidden || isDisabled ? 0.5 : 1)
        .contentShape(Rectangle())
        .onTapGesture {
            if !isDisabled {
                onLegendTap?(segment)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isDisabled ? [] : (isHidden ? .isButton : [.isButton, .isSelected]))
    }

    /// `.empty-state`: a faint chart icon over the message, in the middle.
    private var emptyState: some View {
        VStack(spacing: DesignSystem.Spaces.one) {
            MaterialDesignIconsImage(icon: .chartBoxIcon, size: 48)
                .foregroundStyle(Color(uiColor: .secondaryLabel))
                .opacity(0.3)
            Text(emptyMessage ?? "")
                .font(DesignSystem.Font.body)
                .foregroundStyle(Color(uiColor: .secondaryLabel))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, DesignSystem.Spaces.two)
    }
}

private let sampleSegments: [HABarSegment] = [
    .init(id: "solar", value: 12.4, color: .haWarningColor, label: "Solar", formattedValue: "12.4 kWh"),
    .init(id: "grid", value: 8.1, color: .haPrimary, label: "Grid", formattedValue: "8.1 kWh"),
    .init(id: "battery", value: 0, color: .haSuccessColor, label: "Battery", formattedValue: "0 kWh"),
]

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HADistributionCard(title: "Energy sources", segments: sampleSegments, hiddenSegmentIDs: ["grid"])
        HADistributionCard(segments: [], emptyMessage: "Add entities to display in the distribution chart")
    }
    .padding()
    .background(Color.haNeutralQuietFill)
}

extension HADistributionCard: FrontendComponent {
    public static var frontendComponentName: String { "hui-distribution-card" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
