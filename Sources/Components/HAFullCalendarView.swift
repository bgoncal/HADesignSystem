import Foundation

/// How an ``HAFullCalendar`` lays its days out: the frontend's `FullCalendarView`, for the views a
/// calendar card offers.
public enum HAFullCalendarView: String, CaseIterable, Sendable {
    /// A month of days, each with its events.
    case dayGridMonth
    /// One day and its events.
    case dayGridDay
    /// Seven days from the start of the week, as a list of the days that have events.
    case listWeek
}

extension HAFullCalendarView: FrontendComponent {
    public static var frontendComponentName: String { "ha-full-calendar" }
    public static var frontendComponentVersion: String { "2026-12-21" }
}
