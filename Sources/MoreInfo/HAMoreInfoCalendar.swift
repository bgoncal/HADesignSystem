#if !os(watchOS)
import SwiftUI

/// A calendar's next days, as its more-info dialog lists them: a title with a link to the whole
/// calendar, then each day with something on it, titled ("Today", "Tomorrow", "Wednesday 23
/// December"), with its events: the calendar's dot, when it starts, and what it is. The SwiftUI
/// counterpart of the frontend's `more-info-calendar`, whose `ha-full-calendar` shows the
/// `listWeek` view.
public struct HAMoreInfoCalendar: View {
    /// One day of the list, with its events in the order they come.
    public struct Day: Identifiable {
        public let id: String
        public let title: String
        public let events: [Event]

        public init(id: String, title: String, events: [Event]) {
            self.id = id
            self.title = title
            self.events = events
        }
    }

    /// One event: when it starts (or "All day"), what it is, and its calendar's colour.
    public struct Event: Identifiable {
        public let id: String
        public let time: String
        public let title: String
        public let color: Color

        public init(id: String, time: String, title: String, color: Color) {
            self.id = id
            self.time = time
            self.title = title
            self.color = color
        }
    }

    private let title: String
    private let showMoreTitle: String
    private let days: [Day]?
    private let emptyText: String
    private let onShowMore: (() -> Void)?

    /// `.ha-fc-dot-large`.
    private static let dotSize: CGFloat = 10

    /// - Parameters:
    ///   - days: The days with something on them; `nil` while they are still being read, which
    ///     shows a spinner in their place.
    ///   - emptyText: What is said when no day has anything on it.
    ///   - onShowMore: Opens the whole calendar; `nil` leaves the link out.
    public init(
        title: String,
        showMoreTitle: String,
        days: [Day]?,
        emptyText: String,
        onShowMore: (() -> Void)?
    ) {
        self.title = title
        self.showMoreTitle = showMoreTitle
        self.days = days
        self.emptyText = emptyText
        self.onShowMore = onShowMore
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            // `.header { justify-content: space-between; margin-bottom: var(--ha-space-2) }`
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(.system(size: 20, weight: .medium))
                    .lineLimit(1)
                    .foregroundStyle(Color(uiColor: .label))
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: DesignSystem.Spaces.one)
                if let onShowMore {
                    Button(showMoreTitle, action: onShowMore)
                        .font(.system(size: 14))
                        .foregroundStyle(Color.haPrimary)
                }
            }
            if let days {
                if days.isEmpty {
                    Text(emptyText)
                        .font(.system(size: 14))
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, DesignSystem.Spaces.three)
                } else {
                    VStack(alignment: .leading, spacing: .zero) {
                        ForEach(days) { day in
                            dayView(day)
                        }
                    }
                }
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, DesignSystem.Spaces.three)
            }
        }
    }

    private func dayView(_ day: Day) -> some View {
        VStack(alignment: .leading, spacing: .zero) {
            // `.ha-fc-list-day-header { border-top: 1px solid var(--divider-color) }`, its text
            // `var(--ha-font-size-l)`.
            Divider()
            Text(day.title)
                .font(.system(size: 16))
                .foregroundStyle(Color(uiColor: .label))
                .padding(.vertical, DesignSystem.Spaces.one)
                .accessibilityAddTraits(.isHeader)
            ForEach(day.events) { event in
                // `.ha-fc-list-event { padding-block: 12px }`, the time a quarter of the row.
                HStack(alignment: .firstTextBaseline, spacing: DesignSystem.Spaces.oneAndHalf) {
                    Circle()
                        .fill(event.color)
                        .frame(width: Self.dotSize, height: Self.dotSize)
                        .alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + 4 }
                    Text(event.time)
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                        .frame(width: 72, alignment: .leading)
                    Text(event.title)
                        .foregroundStyle(Color(uiColor: .label))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .font(.system(size: 14))
                .padding(.vertical, DesignSystem.Spaces.oneAndHalf)
                .accessibilityElement(children: .combine)
            }
        }
    }
}

#Preview {
    HAMoreInfoCalendar(
        title: "Upcoming events",
        showMoreTitle: "Show more",
        days: [
            .init(id: "1", title: "Today", events: [
                .init(id: "a", time: "All day", title: "Bins out", color: .green),
                .init(id: "b", time: "18:30", title: "Football practice", color: .green),
            ]),
            .init(id: "2", title: "Wednesday 23 December", events: [
                .init(id: "c", time: "09:00", title: "Dentist", color: .green),
            ]),
        ],
        emptyText: "No events in the next 7 days",
        onShowMore: {}
    )
    .padding()
}

extension HAMoreInfoCalendar: FrontendComponent {
    public static var frontendComponentName: String { "more-info-calendar" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
