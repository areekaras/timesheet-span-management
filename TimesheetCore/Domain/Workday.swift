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
        guard let midnight = calendar.date(byAdding: .day, value: dayOffset, to: startOfDay)
        else { return nil }

        return date(minutesAfter: minuteOfDay, midnight: midnight)
    }

    // Calendar's own matching policies did not keep the minutes of a skipped
    // time (02:30 became 03:00), so the offset is worked out here instead.
    // A clock time is read with the offset in force at midnight. If the clocks
    // changed before that time, it is read with the new offset, unless the time
    // was skipped: then it stays as if the clock had not jumped (02:30 becomes
    // 03:30). A time that happens twice (01:30) is the first one.
    private func date(minutesAfter minutes: Int, midnight: Date) -> Date {
        let timeZone = calendar.timeZone
        let midnightOffset = timeZone.secondsFromGMT(for: midnight)
        let withMidnightOffset = midnight.addingTimeInterval(TimeInterval(minutes) * Self.secondsPerMinute)
        let laterOffset = timeZone.secondsFromGMT(for: withMidnightOffset)
        guard laterOffset != midnightOffset else { return withMidnightOffset }

        let withLaterOffset = withMidnightOffset.addingTimeInterval(TimeInterval(midnightOffset - laterOffset))
        let timeExists = timeZone.secondsFromGMT(for: withLaterOffset) == laterOffset
        return timeExists ? withLaterOffset : withMidnightOffset
    }

    public func skippedTimes(of placement: Placement) -> [SkippedTime] {
        let boundaries: [(SkippedTime.Boundary, Int)] = [
            (.start, placement.startMinute),
            (.end, placement.endMinute),
        ]
        return boundaries.compactMap { boundary, minute in
            guard let date = date(atMinute: minute) else { return nil }

            let clock = calendar.dateComponents([.hour, .minute], from: date)
            let typedMinute = minute % TimeOfDay.minutesPerDay
            let readMinute = (clock.hour ?? 0) * TimeOfDay.minutesPerHour + (clock.minute ?? 0)
            return readMinute == typedMinute ? nil : SkippedTime(boundary: boundary, readAs: date)
        }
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
