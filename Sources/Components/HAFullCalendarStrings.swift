import Foundation

/// The words of an ``HAFullCalendar``, in English unless the caller hands its own:
/// `ui.components.calendar` of the frontend and the calendar library's own.
public struct HAFullCalendarStrings: Sendable {
    public var today: String
    public var allDay: String
    public var noEvents: String
    public var addEvent: String
    public var previous: String
    public var next: String
    public var month: String
    public var day: String
    public var list: String

    public init(
        today: String = "Today",
        allDay: String = "all-day",
        noEvents: String = "No events to display",
        addEvent: String = "Add event",
        previous: String = "Previous",
        next: String = "Next",
        month: String = "Month",
        day: String = "Day",
        list: String = "List"
    ) {
        self.today = today
        self.allDay = allDay
        self.noEvents = noEvents
        self.addEvent = addEvent
        self.previous = previous
        self.next = next
        self.month = month
        self.day = day
        self.list = list
    }
}

extension HAFullCalendarStrings: FrontendComponent {
    public static var frontendComponentName: String { "ha-full-calendar" }
    public static var frontendComponentVersion: String { "2026-12-21" }
}
