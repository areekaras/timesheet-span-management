import Foundation

enum TimesheetFormat {
    static let time = Date.FormatStyle.dateTime.hour().minute()
    static let day = Date.FormatStyle.dateTime.weekday().day().month()

    static func duration(minutes: Int) -> String {
        let secondsPerMinute = 60
        return Duration
            .seconds(minutes * secondsPerMinute)
            .formatted(.units(allowed: [.hours, .minutes], width: .abbreviated))
    }
}
