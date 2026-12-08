import Foundation

/// Converts timeline minutes into calendar dates for a given workday.
public struct Workday: Sendable {
    public let startOfDay: Date
    private let calendar: Calendar

    public init(
        date: Date,
        calendar: Calendar
    ) {
        self.calendar = calendar
        self.startOfDay = calendar.startOfDay(for: date)
    }

    public func date(atMinute minute: Int) -> Date? {
        guard minute >= 0 else { return nil }

        let dayOffset = minute / TimeOfDay.minutesPerDay
        let minuteOfDay = minute % TimeOfDay.minutesPerDay
        guard let day = calendar.date(byAdding: .day, value: dayOffset, to: startOfDay)
        else { return nil }

        return calendar.date(
            bySettingHour: minuteOfDay / TimeOfDay.minutesPerHour,
            minute: minuteOfDay % TimeOfDay.minutesPerHour,
            second: 0,
            of: day
        )
    }
}
