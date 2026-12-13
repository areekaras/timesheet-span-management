import Foundation

/// Converts timeline minutes into calendar dates for a given workday.
public struct Workday: Sendable {
    private static let secondsPerMinute = 60.0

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

    // Real time between the span's dates, so a night with a clock change
    // is an hour longer or shorter than its clock times suggest.
    public func elapsedMinutes(of placement: Placement) -> Int? {
        guard let start = date(atMinute: placement.startMinute),
              let end = date(atMinute: placement.endMinute)
        else { return nil }

        return Int((end.timeIntervalSince(start) / Self.secondsPerMinute).rounded())
    }

    // Positive when the clocks went back during the span, negative when they
    // went forward, zero on a normal day.
    public func clockChangeMinutes(of placement: Placement) -> Int {
        guard let elapsed = elapsedMinutes(of: placement) else { return 0 }
        return elapsed - placement.durationMinutes
    }
}
