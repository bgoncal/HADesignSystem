#if !os(watchOS)
import Foundation

extension HATimeComponents {
    /// The hour of the day from 0 to 23, whichever clock the hours are written on.
    func hourOfDay(on format: HABaseTimeInput.Format) -> Int {
        switch format {
        case .twelve: hours % 12 + (period == .pm ? 12 : 0)
        case .twentyFour: hours
        }
    }

    /// The moment of a day the time is at, for the system's picker, which only knows moments.
    func date(on day: Date, calendar: Calendar, format: HABaseTimeInput.Format) -> Date {
        calendar.date(bySettingHour: hourOfDay(on: format), minute: minutes, second: 0, of: day) ?? day
    }

    /// Takes the hour and minute of a moment, on the clock the hours are written on.
    mutating func setTime(of date: Date, calendar: Calendar, format: HABaseTimeInput.Format) {
        let hour = calendar.component(.hour, from: date)
        minutes = calendar.component(.minute, from: date)
        period = hour < 12 ? .am : .pm
        switch format {
        case .twelve: hours = hour % 12 == 0 ? 12 : hour % 12
        case .twentyFour: hours = hour
        }
    }
}
#endif
