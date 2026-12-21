#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// A card of charts over time, under a title that leads to the history page. Covers the
/// frontend's `hui-history-graph-card` and `hui-statistics-graph-card`, which share this frame:
/// a `card-header` with an `ha-icon-next` link beside the title, and the charts under it with
/// 16 points either side.
///
/// What the charts are is the caller's: a timeline (``HAHistoryTimeline``) and line charts
/// (``HAHistoryChart``) for a history graph, a statistics chart for a statistics graph, or a line
/// of text while they load.
public struct HAHistoryGraphCard<Charts: View>: View {
    private let title: String?
    private let linkLabel: String?
    private let onOpenLink: (() -> Void)?
    private let charts: Charts

    /// - Parameters:
    ///   - title: Over the charts; without one, the charts start at the top of the card.
    ///   - linkLabel: What the link beside the title is read as (`panel.history`).
    ///   - onOpenLink: Where the link beside the title leads: the history page, over the same
    ///     entities and stretch. Without it the title stands alone.
    public init(
        title: String? = nil,
        linkLabel: String? = nil,
        onOpenLink: (() -> Void)? = nil,
        @ViewBuilder charts: () -> Charts
    ) {
        self.title = title
        self.linkLabel = linkLabel
        self.onOpenLink = onOpenLink
        self.charts = charts()
    }

    public var body: some View {
        HACard {
            VStack(alignment: .leading, spacing: .zero) {
                if let title {
                    header(title)
                }
                VStack(alignment: .leading, spacing: .zero) {
                    charts
                }
                .padding(.horizontal, DesignSystem.Spaces.two)
                // `padding: 0 16px 8px`; the charts' own top margin is 16.
                .padding(.top, DesignSystem.Spaces.two)
                .padding(.bottom, DesignSystem.Spaces.one)
            }
        }
    }

    /// `.card-header`: the title, and the link at the far end of its line. No padding under it.
    private func header(_ title: String) -> some View {
        HStack(spacing: DesignSystem.Spaces.one) {
            Text(title)
                .font(DesignSystem.Font.title2)
                .foregroundStyle(Color(uiColor: .label))
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
            if let onOpenLink {
                Button(action: onOpenLink) {
                    MaterialDesignIconsImage(icon: .chevronRightIcon, size: 24)
                        .foregroundStyle(Color(uiColor: .label))
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(linkLabel ?? title))
                // The touch target reaches past the icon without moving it.
                .padding(.trailing, -10)
            }
        }
        .padding(.horizontal, DesignSystem.Spaces.two)
        .padding(.top, DesignSystem.Spaces.oneAndHalf)
        .frame(minHeight: 48)
    }
}

private let sampleGraphStart = Date(timeIntervalSince1970: 1_787_961_600)

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HAHistoryGraphCard(title: "Living room", linkLabel: "History", onOpenLink: {}) {
            HAHistoryChart(
                series: [
                    HAChartSeries(
                        id: "t",
                        name: "Temperature",
                        points: [18.0, 18.5, 19.4, 21, 22.3, 21.6, 20.1].enumerated().map { index, value in
                            .init(date: sampleGraphStart.addingTimeInterval(Double(index) * 3600), value: value)
                        }
                    ),
                ],
                legendValues: ["t": "20.1 °C"]
            )
        }
        HAHistoryGraphCard {
            Text("No state history found.")
                .font(.system(size: 14))
                .frame(maxWidth: .infinity)
        }
    }
    .padding()
    .background(Color.haNeutralQuietFill)
}

extension HAHistoryGraphCard: FrontendComponent {
    public static var frontendComponentName: String { "hui-history-graph-card" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
