#if !os(watchOS)
import SwiftUI

/// A card of long-term statistics as a chart, under a title that leads to the history page. The
/// SwiftUI counterpart of the frontend's `hui-statistics-graph-card`: the frame of
/// ``HAHistoryGraphCard``, with 16 points under the chart rather than 8.
///
/// The chart is the caller's: lines (``HAHistoryChart``) or bars (``HAStatisticsChart``), and
/// the legend under them (``HAEnergyChartLegend``), or a line of text while they load.
public struct HAStatisticsGraphCard<Chart: View>: View {
    private let title: String?
    private let linkLabel: String?
    private let onOpenLink: (() -> Void)?
    private let chart: Chart

    /// - Parameters:
    ///   - linkLabel: What the link beside the title is read as (`panel.history`).
    ///   - onOpenLink: Where the link beside the title leads. Without it the title stands alone.
    public init(
        title: String? = nil,
        linkLabel: String? = nil,
        onOpenLink: (() -> Void)? = nil,
        @ViewBuilder chart: () -> Chart
    ) {
        self.title = title
        self.linkLabel = linkLabel
        self.onOpenLink = onOpenLink
        self.chart = chart()
    }

    public var body: some View {
        HAHistoryGraphCard(title: title, linkLabel: linkLabel, onOpenLink: onOpenLink) {
            // `.content { padding: 16px }`.
            VStack(alignment: .leading, spacing: .zero) {
                chart
            }
            .padding(.bottom, DesignSystem.Spaces.one)
        }
    }
}

private let sampleStart = Date(timeIntervalSince1970: 1_787_961_600)

private let sampleBars: [HAStatisticsBar] = (0 ..< 5).map { day in
    HAStatisticsBar(
        date: sampleStart.addingTimeInterval(Double(day) * 86400),
        contributions: [
            .init(name: "Grid", value: Double(8 + day)),
            .init(name: "Solar", value: Double(12 - day)),
        ]
    )
}

#Preview {
    HAStatisticsGraphCard(title: "Energy", linkLabel: "History", onOpenLink: {}) {
        HAStatisticsChart(
            bars: sampleBars,
            colors: ["Grid": .haPrimary, "Solar": .haWarningColor],
            timeZone: TimeZone(identifier: "UTC") ?? .gmt,
            isOutlined: true,
            showsLegend: false,
            isStacked: false
        )
        HAEnergyChartLegend(
            items: [
                HAEnergyChartLegendItem(id: "Grid", name: "Grid", color: .haPrimary),
                HAEnergyChartLegendItem(id: "Solar", name: "Solar", color: .haWarningColor),
            ],
            hidden: .constant([])
        )
    }
    .padding()
    .background(Color.haNeutralQuietFill)
}

extension HAStatisticsGraphCard: FrontendComponent {
    public static var frontendComponentName: String { "hui-statistics-graph-card" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
