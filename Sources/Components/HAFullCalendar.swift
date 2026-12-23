#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// A calendar's events by month, by day or as a week's list, with what moves between them: the
/// SwiftUI counterpart of the frontend's `ha-full-calendar` as a calendar card draws it on a narrow
/// card. Its name and the arrows to the previous and next period on top, Today and the views under
/// them; in a month, a timed event is a dot and one that lasts all day a bar in its calendar's
/// colour, and a tap on a day opens that day.
///
/// The view and the date shown are the caller's, which reads the events of ``range(of:around:calendar:)``.
public struct HAFullCalendar: View {
    @Environment(\.haRadii) private var radii

    /// `.ha-fc-day-number-today`: 26 tall, 24 wide at least.
    private static let todaySize: CGFloat = 26
    /// The height of a month's day: its number and a line of events.
    private static let monthDayHeight: CGFloat = 52
    /// `--fc-classic-small-dot-width`, and the large dot of a list.
    private static let dotSize: CGFloat = 6
    private static let largeDotSize: CGFloat = 10
    /// The events a month's day shows before it says how many more.
    private static let monthDayEvents = 3

    @Binding private var view: HAFullCalendarView
    @Binding private var date: Date
    private let events: [HACalendarCardEvent]
    private let views: [HAFullCalendarView]
    private let calendar: Calendar
    private let locale: Locale
    private let now: Date
    private let strings: HAFullCalendarStrings
    private let onEvent: (HACalendarCardEvent) -> Void
    private let onAdd: (() -> Void)?

    /// - Parameters:
    ///   - view: The layout shown, which the toggles under the title change.
    ///   - date: Any moment of the period shown, which the arrows, Today and a tap on a day move.
    ///   - calendar: The calendar the days are counted in, with the home's zone.
    ///   - now: What counts as today.
    ///   - onEvent: Opens an event's details.
    ///   - onAdd: Adds an event, with the button under the calendar; `nil` hides it.
    public init(
        view: Binding<HAFullCalendarView>,
        date: Binding<Date>,
        events: [HACalendarCardEvent],
        views: [HAFullCalendarView] = HAFullCalendarView.allCases,
        calendar: Calendar,
        locale: Locale,
        now: Date = Date(),
        strings: HAFullCalendarStrings = HAFullCalendarStrings(),
        onEvent: @escaping (HACalendarCardEvent) -> Void,
        onAdd: (() -> Void)? = nil
    ) {
        _view = view
        _date = date
        self.events = events
        self.views = views
        self.calendar = calendar
        self.locale = locale
        self.now = now
        self.strings = strings
        self.onEvent = onEvent
        self.onAdd = onAdd
    }

    /// The days a view shows around a date, whose events it needs: six weeks for a month, from the
    /// start of the week its first day is in; the day; seven days from the start of its week.
    public static func range(of view: HAFullCalendarView, around date: Date, calendar: Calendar) -> DateInterval {
        switch view {
        case .dayGridMonth:
            let month = calendar.dateInterval(of: .month, for: date) ?? DateInterval(start: date, duration: 0)
            let start = calendar.dateInterval(of: .weekOfYear, for: month.start)?.start ?? month.start
            let end = calendar.date(byAdding: .day, value: 42, to: start) ?? month.end
            return DateInterval(start: start, end: end)
        case .dayGridDay:
            return calendar.dateInterval(of: .day, for: date) ?? DateInterval(start: date, duration: 86400)
        case .listWeek:
            let start = calendar.dateInterval(of: .weekOfYear, for: date)?.start ?? calendar.startOfDay(for: date)
            let end = calendar.date(byAdding: .day, value: 7, to: start) ?? start
            return DateInterval(start: start, end: end)
        }
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: .zero) {
            header
            switch view {
            case .dayGridMonth:
                month
            case .dayGridDay:
                day
            case .listWeek:
                list
            }
            if let onAdd {
                // `ha-button.below`: at the end, `--ha-space-2` under the calendar.
                HStack {
                    Spacer(minLength: .zero)
                    Button(action: onAdd) {
                        Label {
                            Text(strings.addEvent)
                        } icon: {
                            MaterialDesignIconsImage(icon: .plusIcon, size: 18)
                        }
                        .haFont(.system(size: 14, weight: .medium))
                        .padding(.horizontal, DesignSystem.Spaces.oneAndHalf)
                        .frame(height: 32)
                        .foregroundStyle(Color.white)
                        .background(Capsule().fill(Color.haPrimary))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, DesignSystem.Spaces.one)
            }
        }
    }

    // MARK: - Header

    /// `:host([narrow]) .header`: the title and the arrows, then Today and the views.
    private var header: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
            HStack(spacing: DesignSystem.Spaces.one) {
                Text(title)
                    .haFont(.system(size: 22))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: .zero)
                arrow(.chevronLeftIcon, label: strings.previous, by: -1)
                arrow(.chevronRightIcon, label: strings.next, by: 1)
            }
            HStack(spacing: DesignSystem.Spaces.two) {
                Button(strings.today) {
                    date = now
                }
                .haFont(.system(size: 14, weight: .medium))
                .foregroundStyle(Color.haPrimary)
                .buttonStyle(.plain)
                .disabled(Self.range(of: view, around: date, calendar: calendar).contains(now))
                Spacer(minLength: .zero)
                if views.count > 1 {
                    HAButtonToggleGroup(
                        buttons: views.map { view in
                            HAToggleButton(id: view.rawValue, label: label(of: view), icon: icon(of: view))
                        },
                        selection: Binding(
                            get: { view.rawValue },
                            set: { value in
                                if let value, let newView = HAFullCalendarView(rawValue: value) {
                                    view = newView
                                }
                            }
                        )
                    )
                }
            }
        }
        .padding(.horizontal, DesignSystem.Spaces.one)
        .padding(.bottom, DesignSystem.Spaces.one)
    }

    private func arrow(_ icon: MaterialDesignIcons, label: String, by step: Int) -> some View {
        Button {
            let component: Calendar.Component = switch view {
            case .dayGridMonth: .month
            case .dayGridDay: .day
            case .listWeek: .weekOfYear
            }
            date = calendar.date(byAdding: component, value: step, to: date) ?? date
        } label: {
            MaterialDesignIconsImage(icon: icon, size: 24)
                .frame(width: 32, height: 32)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(label))
    }

    /// The period's name: "December 2026", "December 16, 2026", "Dec 14 – 20, 2026".
    private var title: String {
        switch view {
        case .dayGridMonth:
            return date.formatted(style.month(.wide).year())
        case .dayGridDay:
            return date.formatted(style.month(.wide).day().year())
        case .listWeek:
            let range = Self.range(of: .listWeek, around: date, calendar: calendar)
            let last = calendar.date(byAdding: .day, value: -1, to: range.end) ?? range.end
            return (range.start ..< last).formatted(
                Date.IntervalFormatStyle(
                    date: .abbreviated,
                    time: .omitted,
                    locale: locale,
                    calendar: calendar,
                    timeZone: calendar.timeZone
                )
            )
        }
    }

    private var style: Date.FormatStyle {
        Date.FormatStyle(locale: locale, calendar: calendar, timeZone: calendar.timeZone)
    }

    private func label(of view: HAFullCalendarView) -> String {
        switch view {
        case .dayGridMonth: strings.month
        case .dayGridDay: strings.day
        case .listWeek: strings.list
        }
    }

    /// `mdiViewModule`, `mdiViewDay`, `mdiViewAgenda`.
    private func icon(of view: HAFullCalendarView) -> MaterialDesignIcons {
        switch view {
        case .dayGridMonth: .viewModuleIcon
        case .dayGridDay: .viewDayIcon
        case .listWeek: .viewAgendaIcon
        }
    }

    // MARK: - Month

    private var month: some View {
        let range = Self.range(of: .dayGridMonth, around: date, calendar: calendar)
        let days = (0 ..< 42).compactMap { calendar.date(byAdding: .day, value: $0, to: range.start) }
        let weekdays = days.prefix(7).map { $0.formatted(style.weekday(.abbreviated)) }
        return VStack(spacing: .zero) {
            HStack(spacing: .zero) {
                ForEach(Array(weekdays.enumerated()), id: \.offset) { _, weekday in
                    Text(weekday)
                        .haFont(.system(size: 12, weight: .medium))
                        .haSecondaryText()
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, DesignSystem.Spaces.half)
                }
            }
            Rectangle().fill(Color.haDivider).frame(height: DesignSystem.Border.Width.default)
            ForEach(0 ..< 6, id: \.self) { week in
                HStack(spacing: .zero) {
                    ForEach(days[(week * 7) ..< (week * 7 + 7)], id: \.self) { day in
                        monthDay(day)
                    }
                }
                Rectangle().fill(Color.haDivider).frame(height: DesignSystem.Border.Width.default)
            }
        }
    }

    private func monthDay(_ day: Date) -> some View {
        let isToday = calendar.isDate(day, inSameDayAs: now)
        let isInMonth = calendar.isDate(day, equalTo: date, toGranularity: .month)
        let isPast = day < calendar.startOfDay(for: now)
        let dayEvents = events(on: day)
        return Button {
            date = day
            if views.contains(.dayGridDay) {
                view = .dayGridDay
            }
        } label: {
            VStack(spacing: 2) {
                Text(day.formatted(style.day()))
                    .haFont(.system(size: 13))
                    .haTextStyle(.primary, unless: isToday ? Color.white : isInMonth ? nil : .secondary)
                    .frame(minWidth: 24, minHeight: Self.todaySize)
                    .background(isToday ? Circle().fill(Color.haPrimary) : nil)
                VStack(spacing: 2) {
                    ForEach(dayEvents.prefix(Self.monthDayEvents)) { event in
                        if event.isAllDay || !calendar.isDate(event.start, inSameDayAs: event.end - 1) {
                            RoundedRectangle(cornerRadius: 1.5)
                                .fill(event.color)
                                .frame(height: 3)
                        } else {
                            Circle()
                                .fill(event.color)
                                .frame(width: Self.dotSize, height: Self.dotSize)
                        }
                    }
                    if dayEvents.count > Self.monthDayEvents {
                        Text(verbatim: "+\(dayEvents.count - Self.monthDayEvents)")
                            .haFont(.system(size: 9))
                            .haSecondaryText()
                    }
                }
                .opacity(isPast ? 0.5 : 1)
                .padding(.horizontal, 3)
                Spacer(minLength: .zero)
            }
            .frame(maxWidth: .infinity, minHeight: Self.monthDayHeight, alignment: .top)
            .padding(.top, DesignSystem.Spaces.half)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(day.formatted(style.month(.wide).day())))
    }

    // MARK: - Day

    private var day: some View {
        let dayEvents = events(on: date)
        return VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
            Text(date.formatted(style.weekday(.wide)))
                .haFont(.system(size: 13, weight: .medium))
                .haSecondaryText()
                .frame(maxWidth: .infinity)
                .padding(.vertical, DesignSystem.Spaces.half)
            Rectangle().fill(Color.haDivider).frame(height: DesignSystem.Border.Width.default)
            if dayEvents.isEmpty {
                noEvents
            }
            ForEach(dayEvents) { event in
                Button {
                    onEvent(event)
                } label: {
                    if event.isAllDay || !calendar.isDate(event.start, inSameDayAs: event.end - 1) {
                        // A row event: the title on its calendar's colour.
                        Text(event.title)
                            .haFont(.system(size: 13, weight: .medium))
                            .lineLimit(1)
                            .foregroundStyle(Color.white)
                            .padding(.horizontal, DesignSystem.Spaces.half)
                            .padding(.vertical, 2)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(RoundedRectangle(cornerRadius: radii(4)).fill(event.color))
                    } else {
                        HStack(spacing: DesignSystem.Spaces.half) {
                            Circle().fill(event.color).frame(width: Self.dotSize, height: Self.dotSize)
                            Text(event.start.formatted(style.hour().minute()))
                                .haSecondaryText()
                            Text(event.title)
                                .lineLimit(1)
                            Spacer(minLength: .zero)
                        }
                        .haFont(.system(size: 13))
                        .contentShape(Rectangle())
                    }
                }
                .buttonStyle(.plain)
                .padding(.horizontal, DesignSystem.Spaces.half)
            }
        }
        .padding(.bottom, DesignSystem.Spaces.one)
    }

    // MARK: - List

    private var list: some View {
        let range = Self.range(of: .listWeek, around: date, calendar: calendar)
        let days = (0 ..< 7).compactMap { calendar.date(byAdding: .day, value: $0, to: range.start) }
            .map { ($0, events(on: $0)) }
            .filter { !$0.1.isEmpty }
        return VStack(alignment: .leading, spacing: .zero) {
            if days.isEmpty {
                noEvents
            }
            ForEach(days, id: \.0) { day, dayEvents in
                // `.ha-fc-list-day-header`: the weekday at the start, the date at the end.
                HStack {
                    Text(day.formatted(style.weekday(.wide)))
                    Spacer(minLength: DesignSystem.Spaces.one)
                    Text(day.formatted(style.month(.wide).day().year()))
                }
                .haFont(.system(size: 14, weight: .medium))
                .padding(.horizontal, DesignSystem.Spaces.oneAndHalf)
                .padding(.vertical, DesignSystem.Spaces.one)
                .frame(maxWidth: .infinity)
                .background(Color.haNeutralQuietFill)
                ForEach(dayEvents) { event in
                    Button {
                        onEvent(event)
                    } label: {
                        HStack(alignment: .firstTextBaseline, spacing: DesignSystem.Spaces.oneAndHalf) {
                            Text(time(of: event, on: day))
                                .haSecondaryText()
                                // A range wraps under its start rather than being cut, as the
                                // frontend's narrow list does.
                                .fixedSize(horizontal: false, vertical: true)
                                .frame(width: 96, alignment: .leading)
                            Circle()
                                .fill(event.color)
                                .frame(width: Self.largeDotSize, height: Self.largeDotSize)
                            Text(event.title)
                                .fixedSize(horizontal: false, vertical: true)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .haFont(.system(size: 14))
                        .multilineTextAlignment(.leading)
                        .padding(.horizontal, DesignSystem.Spaces.oneAndHalf)
                        .padding(.vertical, DesignSystem.Spaces.one)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    Rectangle().fill(Color.haDivider).frame(height: DesignSystem.Border.Width.default)
                }
            }
        }
    }

    /// The time column of a list: "all-day", or when it starts and ends that day.
    private func time(of event: HACalendarCardEvent, on day: Date) -> String {
        guard !event.isAllDay else {
            return strings.allDay
        }
        let dayStart = calendar.startOfDay(for: day)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) ?? dayStart
        if event.start <= dayStart, event.end >= dayEnd {
            return strings.allDay
        }
        let clock = style.hour().minute()
        let start = max(event.start, dayStart).formatted(clock)
        guard event.end > event.start else {
            return start
        }
        return "\(start) – \(min(event.end, dayEnd).formatted(clock))"
    }

    private var noEvents: some View {
        Text(strings.noEvents)
            .haFont(.system(size: 14))
            .haSecondaryText()
            .frame(maxWidth: .infinity)
            .padding(.vertical, DesignSystem.Spaces.three)
    }

    /// A day's events: those lasting all day or longer first, then by when they start, the longer
    /// first, then by name: the frontend's `start,-duration,allDay,title` as a day shows it.
    private func events(on day: Date) -> [HACalendarCardEvent] {
        let dayStart = calendar.startOfDay(for: day)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) ?? dayStart
        return events
            .filter { event in
                event.start < dayEnd && (event.end > dayStart || (event.end == event.start && event.start >= dayStart))
            }
            .sorted { lhs, rhs in
                let lhsSpans = lhs.isAllDay || !calendar.isDate(lhs.start, inSameDayAs: lhs.end - 1)
                let rhsSpans = rhs.isAllDay || !calendar.isDate(rhs.start, inSameDayAs: rhs.end - 1)
                if lhsSpans != rhsSpans {
                    return lhsSpans
                }
                if lhs.start != rhs.start {
                    return lhs.start < rhs.start
                }
                let lhsDuration = lhs.end.timeIntervalSince(lhs.start)
                let rhsDuration = rhs.end.timeIntervalSince(rhs.start)
                if lhsDuration != rhsDuration {
                    return lhsDuration > rhsDuration
                }
                return lhs.title < rhs.title
            }
    }
}

/// Wednesday 16 December 2026, noon UTC, pinned so the gallery draws the same month every run.
private let sampleNow = Date(timeIntervalSince1970: 1_797_422_400)

private let sampleCalendar: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "UTC") ?? .gmt
    calendar.firstWeekday = 2
    return calendar
}()

private let sampleEvents = [
    HACalendarCardEvent(
        id: "1",
        title: "Dentist",
        start: sampleNow.addingTimeInterval(-3 * 3600),
        end: sampleNow.addingTimeInterval(-2 * 3600),
        color: .blue
    ),
    HACalendarCardEvent(
        id: "2",
        title: "Bins out",
        start: sampleCalendar.startOfDay(for: sampleNow),
        end: sampleCalendar.startOfDay(for: sampleNow).addingTimeInterval(86400),
        color: .green,
        isAllDay: true
    ),
    HACalendarCardEvent(
        id: "3",
        title: "Football",
        start: sampleNow.addingTimeInterval(2 * 86400 + 6 * 3600),
        end: sampleNow.addingTimeInterval(2 * 86400 + 8 * 3600),
        color: .orange
    ),
]

#Preview {
    ScrollView {
        VStack(spacing: DesignSystem.Spaces.two) {
            ForEach(HAFullCalendarView.allCases, id: \.self) { view in
                HACard {
                    HAFullCalendar(
                        view: .constant(view),
                        date: .constant(sampleNow),
                        events: sampleEvents,
                        calendar: sampleCalendar,
                        locale: Locale(identifier: "en_US"),
                        now: sampleNow,
                        onEvent: { _ in },
                        onAdd: {}
                    )
                    .padding(DesignSystem.Spaces.one)
                }
            }
        }
        .padding()
    }
}

extension HAFullCalendar: FrontendComponent {
    public static var frontendComponentName: String { "ha-full-calendar" }
    public static var frontendComponentVersion: String { "2026-12-21" }
}

#endif
