#if os(iOS)
import Foundation
@testable import HADesignSystemKit
import Testing

/// How ``HACalendarMonthGrid`` lays a month out: weeks from the calendar's first weekday, and only
/// as many as the month spans.
struct HACalendarMonthGridTests {
    private func calendar(firstWeekday: Int) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .gmt
        calendar.firstWeekday = firstWeekday
        return calendar
    }

    @Test func aMonthFromSundayStartsOnItsWeekday() {
        // 1 December 2026 is a Tuesday: two days of November lead the first week.
        let weeks = HACalendarMonthGrid.weekRows(
            of: DateComponents(year: 2026, month: 12),
            calendar: calendar(firstWeekday: 1)
        )
        #expect(weeks.count == 5)
        #expect(weeks[0].prefix(2).allSatisfy { $0 == nil })
        #expect(weeks[0][2] == DateComponents(year: 2026, month: 12, day: 1))
        #expect(weeks[4][4] == DateComponents(year: 2026, month: 12, day: 31))
        #expect(weeks[4][5] == nil)
        #expect(weeks.allSatisfy { $0.count == 7 })
    }

    @Test func aMonthThatFitsFourWeeksTakesFour() {
        // February 2027 starts on a Monday and has 28 days.
        let weeks = HACalendarMonthGrid.weekRows(
            of: DateComponents(year: 2027, month: 2),
            calendar: calendar(firstWeekday: 2)
        )
        #expect(weeks.count == 4)
        #expect(weeks[0][0] == DateComponents(year: 2027, month: 2, day: 1))
        #expect(weeks[3][6] == DateComponents(year: 2027, month: 2, day: 28))
    }

    @Test func aMonthCanSpanSixWeeks() {
        // August 2026 starts on a Saturday and has 31 days.
        let weeks = HACalendarMonthGrid.weekRows(
            of: DateComponents(year: 2026, month: 8),
            calendar: calendar(firstWeekday: 1)
        )
        #expect(weeks.count == 6)
    }
}
#endif
