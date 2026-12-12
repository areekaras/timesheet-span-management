import Foundation

// Set by the employer, not read from the phone, so a timesheet gives the
// same total wherever the employee opens it.
public struct TimesheetSettings: Equatable, Sendable {
    public enum HourCounting: Equatable, Sendable {
        case elapsed
        case byTheClock
    }

    public let workTimeZone: TimeZone
    public let hourCounting: HourCounting

    public init(
        workTimeZone: TimeZone,
        hourCounting: HourCounting
    ) {
        self.workTimeZone = workTimeZone
        self.hourCounting = hourCounting
    }

    public var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = workTimeZone
        return calendar
    }
}
