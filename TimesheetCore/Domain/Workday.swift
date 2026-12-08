import Foundation

/// Converts timeline minutes into calendar dates for a given workday.
public struct Workday: Sendable {
    public let startOfDay: Date
    private let calendar: Calendar

    public init(date: Date, calendar: Calendar) {
        self.calendar = calendar
        self.startOfDay = calendar.startOfDay(for: date)
    }

    public func date(atMinute minute: Int) -> Date? {
        let minutesPerDay = TimeOfDay.minutesPerDay
        let minuteOfDay = minute % minutesPerDay
        guard minute >= 0,
              let day = calendar.date(byAdding: .day, value: minute / minutesPerDay, to: startOfDay)
        else { return nil }
        return calendar.date(bySettingHour: minuteOfDay / 60, minute: minuteOfDay % 60, second: 0, of: day)
    }
}
