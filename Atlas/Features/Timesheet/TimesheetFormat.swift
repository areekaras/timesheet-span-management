import Foundation

enum TimesheetFormat {
    static func time(in timeZone: TimeZone) -> Date.FormatStyle {
        Date.FormatStyle(timeZone: timeZone).hour().minute()
    }

    static func day(in timeZone: TimeZone) -> Date.FormatStyle {
        Date.FormatStyle(timeZone: timeZone).weekday().day().month()
    }

    static func duration(minutes: Int) -> String {
        let secondsPerMinute = 60
        return Duration
            .seconds(minutes * secondsPerMinute)
            .formatted(.units(allowed: [.hours, .minutes], width: .abbreviated))
    }
}
