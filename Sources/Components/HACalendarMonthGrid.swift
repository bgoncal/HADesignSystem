#if !os(watchOS)
import SFSafeSymbols
import SwiftUI

/// A month of days to pick one from, drawn compactly: the month's name (which opens a month and
/// year picker), arrows to the months either side, the weekdays from the locale's first, and only
/// as many weeks as the month spans, each a row about as tall as a list's. Today is in the
/// theme's colour, the day picked in a filled circle, and under a day a dot in the colour of each
/// calendar with something on it. A swipe across the weeks moves a month.
///
/// The calendar page's month, as the system's calendar has it; the frontend's `ha-full-calendar`
/// in its `dayGridMonth` view, whose title and arrows it keeps.
public struct HACalendarMonthGrid: View {
    @Binding private var selection: DateComponents
    @Binding private var visibleMonth: DateComponents
    /// The colours of the dots under a day, by its year, month and day.
    private let dots: [DateComponents: [Color]]
    private let calendar: Calendar
    private let locale: Locale
    private let today: Date

    @Environment(\.layoutDirection) private var layoutDirection
    @State private var isPickingMonth = false
    /// Where the month coming in comes from: the next from the trailing edge, the previous from
    /// the leading one.
    @State private var incomingEdge: Edge = .trailing

    /// A week's row: about the height of a list's row, growing with the text.
    @ScaledMetric(relativeTo: .title3) private var rowHeight: CGFloat = 46
    /// The circle around a day's number, for the day picked.
    @ScaledMetric(relativeTo: .title3) private var circleSize: CGFloat = 34
    @ScaledMetric(relativeTo: .title3) private var dotSize: CGFloat = 5

    /// Beyond three, dots crowd a day and stop reading as calendars.
    private static let maximumDots = 3
    /// How far a swipe goes before it moves a month.
    private static let swipeDistance: CGFloat = 40
    /// How many years either side of the month shown the picker offers.
    private static let pickerYears = 100

    /// - Parameters:
    ///   - selection: the day picked, as its year, month and day.
    ///   - visibleMonth: the month on screen, as its year and month.
    ///   - calendar: the calendar and time zone days are counted in; its first weekday is the
    ///     locale's.
    ///   - today: the day drawn as today.
    public init(
        selection: Binding<DateComponents>,
        visibleMonth: Binding<DateComponents>,
        dots: [DateComponents: [Color]],
        calendar: Calendar,
        locale: Locale = .current,
        today: Date = Date()
    ) {
        self._selection = selection
        self._visibleMonth = visibleMonth
        self.dots = dots
        self.calendar = calendar
        self.locale = locale
        self.today = today
    }

    /// The calendar, writing and starting its weeks as the locale does.
    private var working: Calendar {
        var working = calendar
        working.locale = locale
        return working
    }

    public var body: some View {
        VStack(spacing: DesignSystem.Spaces.one) {
            header
            if isPickingMonth {
                monthPicker
                    .transition(.opacity)
            } else {
                VStack(spacing: .zero) {
                    weekdayHeader
                    weeks
                }
                .transition(.opacity)
            }
        }
        .padding(.vertical, DesignSystem.Spaces.one)
        // A day picked in another month (Today, from elsewhere) brings its month on screen.
        .onChange(of: selection) { day in
            let month = DateComponents(year: day.year, month: day.month)
            if month != Self.month(of: visibleMonth) {
                show(month)
            }
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: DesignSystem.Spaces.one) {
            Button {
                withAnimation(.easeInOut(duration: 0.25)) {
                    isPickingMonth.toggle()
                }
            } label: {
                HStack(spacing: DesignSystem.Spaces.half) {
                    Text(monthTitle)
                        .font(.headline)
                        .foregroundStyle(isPickingMonth ? Color.haPrimary : Color(uiColor: .label))
                    Image(systemSymbol: .chevronRight)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.haPrimary)
                        .rotationEffect(.degrees(isPickingMonth ? 90 : 0))
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(isPickingMonth ? .isSelected : [])
            Spacer(minLength: .zero)
            if !isPickingMonth {
                arrow(.chevronLeft, label: HADesignSystemEnvironment.current.strings.previousMonth, months: -1)
                arrow(.chevronRight, label: HADesignSystemEnvironment.current.strings.nextMonth, months: 1)
            }
        }
        .padding(.horizontal, DesignSystem.Spaces.one)
    }

    private func arrow(_ symbol: SFSymbol, label: String, months: Int) -> some View {
        Button {
            move(by: months)
        } label: {
            Image(systemSymbol: symbol)
                .font(.title3.weight(.medium))
                .foregroundStyle(Color.haPrimary)
                // Flipped with the layout: the previous month is on the leading side.
                .flipsForRightToLeftLayoutDirection(true)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    /// "December 2026", as the locale writes a month and its year.
    private var monthTitle: String {
        guard let date = working.date(from: Self.firstDay(of: visibleMonth)) else {
            return ""
        }
        var style = Date.FormatStyle(date: .omitted, time: .omitted, locale: locale, calendar: working)
            .month(.wide)
            .year()
        style.timeZone = working.timeZone
        return date.formatted(style)
    }

    // MARK: - Weeks

    /// The weekdays' short names, from the locale's first.
    private var weekdayHeader: some View {
        let symbols = working.shortStandaloneWeekdaySymbols
        let first = working.firstWeekday - 1
        let ordered = Array(symbols[first...] + symbols[..<first])
        return HStack(spacing: .zero) {
            // By position: some locales repeat a short name.
            ForEach(Array(ordered.enumerated()), id: \.offset) { _, symbol in
                Text(symbol.uppercased(with: locale))
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.bottom, DesignSystem.Spaces.half)
        .accessibilityHidden(true)
    }

    private var weeks: some View {
        let rows = Self.weekRows(of: visibleMonth, calendar: working)
        return VStack(spacing: .zero) {
            ForEach(Array(rows.enumerated()), id: \.offset) { _, week in
                HStack(spacing: .zero) {
                    ForEach(Array(week.enumerated()), id: \.offset) { _, day in
                        if let day {
                            dayCell(day)
                        } else {
                            Color.clear
                                .frame(maxWidth: .infinity)
                        }
                    }
                }
                .frame(height: rowHeight)
            }
        }
        .id("\(visibleMonth.year ?? 0)-\(visibleMonth.month ?? 0)")
        .transition(.asymmetric(
            insertion: .move(edge: incomingEdge).combined(with: .opacity),
            removal: .move(edge: incomingEdge == .trailing ? .leading : .trailing).combined(with: .opacity)
        ))
        .clipped()
        .contentShape(Rectangle())
        // Along with the list's scrolling, which takes the vertical drags.
        .simultaneousGesture(
            DragGesture(minimumDistance: 20)
                .onEnded { value in
                    let width = value.translation.width
                    guard abs(width) > Self.swipeDistance, abs(width) > abs(value.translation.height) else {
                        return
                    }
                    // Towards the leading edge is forward, whichever way the layout runs.
                    move(by: (width < 0) != (layoutDirection == .rightToLeft) ? 1 : -1)
                }
        )
    }

    private func dayCell(_ day: DateComponents) -> some View {
        let date = working.date(from: day) ?? today
        let isSelected = day.year == selection.year && day.month == selection.month && day.day == selection.day
        let isToday = working.isDate(date, inSameDayAs: today)
        let colors = Array((dots[day] ?? []).prefix(Self.maximumDots))
        var number = Date.FormatStyle(locale: locale, calendar: working).day()
        number.timeZone = working.timeZone
        return Button {
            selection = day
        } label: {
            VStack(spacing: DesignSystem.Spaces.micro) {
                Text(date.formatted(number))
                    .font(.title3.weight(isToday || isSelected ? .semibold : .regular))
                    .monospacedDigit()
                    .foregroundStyle(isSelected ? Color.white : isToday ? Color.haPrimary : Color(uiColor: .label))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(width: circleSize, height: circleSize)
                    .background {
                        if isSelected {
                            Circle()
                                .fill(Color.haPrimary)
                        }
                    }
                HStack(spacing: DesignSystem.Spaces.micro) {
                    ForEach(Array(colors.enumerated()), id: \.offset) { _, color in
                        Circle()
                            .fill(color)
                            .frame(width: dotSize, height: dotSize)
                    }
                }
                .frame(height: dotSize)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityDate(date))
        .accessibilityValue(colors.isEmpty ? "" : HADesignSystemEnvironment.current.strings.calendarDayHasEvents)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// "Monday 21 December 2026", as the locale says a whole date.
    private func accessibilityDate(_ date: Date) -> String {
        var style = Date.FormatStyle(date: .complete, time: .omitted, locale: locale, calendar: working)
        style.timeZone = working.timeZone
        return date.formatted(style)
    }

    // MARK: - Month and year

    private var monthPicker: some View {
        let year = visibleMonth.year ?? working.component(.year, from: today)
        let month = visibleMonth.month ?? 1
        return HStack(spacing: .zero) {
            Picker(
                "",
                selection: Binding(get: { month }, set: { visibleMonth = DateComponents(year: year, month: $0) })
            ) {
                ForEach(Array(working.standaloneMonthSymbols.enumerated()), id: \.offset) { index, name in
                    Text(name).tag(index + 1)
                }
            }
            .pickerStyle(.wheel)
            .frame(maxWidth: .infinity)
            .clipped()
            Picker(
                "",
                selection: Binding(get: { year }, set: { visibleMonth = DateComponents(year: $0, month: month) })
            ) {
                ForEach((year - Self.pickerYears) ... (year + Self.pickerYears), id: \.self) { year in
                    Text(verbatim: String(year)).tag(year)
                }
            }
            .pickerStyle(.wheel)
            .frame(maxWidth: .infinity)
            .clipped()
        }
        .frame(height: rowHeight * 5)
    }

    // MARK: - Moving

    private func move(by months: Int) {
        guard let first = working.date(from: Self.firstDay(of: visibleMonth)),
              let next = working.date(byAdding: .month, value: months, to: first) else {
            return
        }
        let components = working.dateComponents([.year, .month], from: next)
        incomingEdge = months > 0 ? .trailing : .leading
        withAnimation(.easeInOut(duration: 0.3)) {
            visibleMonth = DateComponents(year: components.year, month: components.month)
        }
    }

    private func show(_ month: DateComponents) {
        let isLater = (month.year ?? 0, month.month ?? 0) > (visibleMonth.year ?? 0, visibleMonth.month ?? 0)
        incomingEdge = isLater ? .trailing : .leading
        withAnimation(.easeInOut(duration: 0.3)) {
            visibleMonth = month
        }
    }

    private static func month(of components: DateComponents) -> DateComponents {
        DateComponents(year: components.year, month: components.month)
    }

    private static func firstDay(of month: DateComponents) -> DateComponents {
        DateComponents(year: month.year, month: month.month, day: 1)
    }

    /// The month's days in weeks from the calendar's first weekday, `nil` where a week runs into
    /// the month before or after: only as many weeks as the month spans.
    static func weekRows(of month: DateComponents, calendar: Calendar) -> [[DateComponents?]] {
        guard let first = calendar.date(from: firstDay(of: month)),
              let days = calendar.range(of: .day, in: .month, for: first) else {
            return []
        }
        let leading = (calendar.component(.weekday, from: first) - calendar.firstWeekday + 7) % 7
        var cells: [DateComponents?] = Array(repeating: nil, count: leading)
        cells += days.map { DateComponents(year: month.year, month: month.month, day: $0) }
        cells += Array(repeating: nil, count: (7 - cells.count % 7) % 7)
        return stride(from: 0, to: cells.count, by: 7).map { Array(cells[$0 ..< $0 + 7]) }
    }
}

#Preview {
    HACalendarMonthGrid(
        selection: .constant(DateComponents(year: 2026, month: 12, day: 18)),
        visibleMonth: .constant(DateComponents(year: 2026, month: 12)),
        dots: [
            DateComponents(year: 2026, month: 12, day: 18): [.blue, .orange],
            DateComponents(year: 2026, month: 12, day: 24): [.green],
        ],
        calendar: Calendar(identifier: .gregorian)
    )
    .padding()
}

extension HACalendarMonthGrid: FrontendComponent {
    public static var frontendComponentName: String { "ha-full-calendar" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
