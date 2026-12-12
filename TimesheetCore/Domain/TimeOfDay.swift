import Foundation

public struct TimeOfDay: Hashable, Comparable, Sendable {
    public static let minutesPerHour = 60
    public static let hoursPerDay = 24
    public static let minutesPerDay = hoursPerDay * minutesPerHour

    public static let defaultSpanStart = TimeOfDay(minutesSinceMidnight: 9 * minutesPerHour)

    public let minutesSinceMidnight: Int

    public init?(
        hour: Int,
        minute: Int
    ) {
        guard (0..<Self.hoursPerDay).contains(hour),
              (0..<Self.minutesPerHour).contains(minute)
        else { return nil }

        minutesSinceMidnight = hour * Self.minutesPerHour + minute
    }

    /// Parses strict 24-hour "H:mm" or "HH:mm" input. Returns nil for anything else.
    public init?(_ text: String) {
        let parts = text
            .trimmingCharacters(in: .whitespaces)
            .split(separator: ":", omittingEmptySubsequences: false)
        guard parts.count == 2 else { return nil }

        let hourText = parts[0]
        let minuteText = parts[1]
        guard (1...2).contains(hourText.count),
              minuteText.count == 2,
              let hour = Self.number(from: hourText),
              let minute = Self.number(from: minuteText)
        else { return nil }

        self.init(hour: hour, minute: minute)
    }

    public init?(
        date: Date,
        calendar: Calendar
    ) {
        let components = calendar.dateComponents([.hour, .minute], from: date)
        guard let hour = components.hour, let minute = components.minute else { return nil }

        self.init(hour: hour, minute: minute)
    }

    private init(minutesSinceMidnight: Int) {
        self.minutesSinceMidnight = minutesSinceMidnight
    }

    public func adding(minutes: Int) -> TimeOfDay {
        let minutesPerDay = Self.minutesPerDay
        let wrapped = ((minutesSinceMidnight + minutes) % minutesPerDay + minutesPerDay) % minutesPerDay
        return TimeOfDay(minutesSinceMidnight: wrapped)
    }

    public var hour: Int { minutesSinceMidnight / Self.minutesPerHour }
    public var minute: Int { minutesSinceMidnight % Self.minutesPerHour }

    public static func < (lhs: TimeOfDay, rhs: TimeOfDay) -> Bool {
        lhs.minutesSinceMidnight < rhs.minutesSinceMidnight
    }

    private static func number(from text: Substring) -> Int? {
        guard text.allSatisfy({ $0.isASCII && $0.isNumber }) else { return nil }
        return Int(text)
    }
}
