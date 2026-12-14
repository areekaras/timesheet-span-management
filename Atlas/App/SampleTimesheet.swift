#if DEBUG
import Foundation
import TimesheetCore

/// Demo data for reviewers and previews. Compiled into debug builds only.
enum SampleTimesheet {
    static let overnightShift: [TimeSpan] = [
        span(.work, from: (18, 0), to: (22, 0)),
        span(.lunch, from: (22, 0), to: (22, 30)),
        span(.work, from: (22, 30), to: (2, 0)),
        span(.paidBreak, from: (2, 0), to: (2, 15)),
        span(.lunch, from: (2, 15), to: (2, 45)),
        span(.work, from: (2, 45), to: (6, 0)),
    ]

    static let settings = TimesheetSettings(workTimeZone: .current, hourCounting: .elapsed)

    static let rowStates: [TimeSpan] = [
        span(.work, from: (22, 0), to: (2, 0)),
        span(.lunch, from: (2, 0), to: (2, 30), isEnabled: false),
        span(.paidBreak, from: (3, 0), to: (3, 0)),
        TimeSpan(kind: .work, start: nil, end: TimeOfDay(hour: 8, minute: 0)),
        span(.lunch, from: (12, 0), to: (11, 30)),
    ]

    // MARK: - Clock changes in New York

    // New York, 2026: clocks go forward on the night of 7 to 8 March and back
    // on the night of 31 October to 1 November.
    static let newYork = TimeZone(identifier: "America/New_York") ?? .gmt
    static let newYorkSettings = TimesheetSettings(workTimeZone: newYork, hourCounting: .elapsed)
    static let clocksGoForwardNight = newYorkNoon(month: 3, day: 7)
    static let clocksGoBackNight = newYorkNoon(month: 10, day: 31)

    // No time typed between 01:00 and 03:00, where times are skipped or happen
    // twice, so only the clock-change note shows.
    static let newYorkNightShift: [TimeSpan] = [
        span(.work, from: (22, 0), to: (0, 0)),
        span(.lunch, from: (0, 0), to: (0, 30)),
        span(.work, from: (0, 30), to: (6, 0)),
    ]

    static let skippedEndShift: [TimeSpan] = [
        span(.work, from: (22, 0), to: (2, 30)),
    ]

    static let dstDemoArgument = "-dstDemo"

    @MainActor
    static func newYorkTimesheet(
        on night: Date,
        spans: [TimeSpan],
        hourCounting: TimesheetSettings.HourCounting
    ) -> TimesheetViewModel {
        TimesheetViewModel(
            workdayDate: night,
            spans: spans,
            settings: TimesheetSettings(workTimeZone: newYork, hourCounting: hourCounting)
        )
    }

    struct ClockChangeRow: Identifiable {
        let id: String
        let item: ResolvedSpan
        let workday: Workday
        let hourCounting: TimesheetSettings.HourCounting
    }

    static var clockChangeRows: [ClockChangeRow] {
        let nightShift = span(.work, from: (22, 0), to: (6, 0))
        return [
            clockChangeRow("Clocks go back, real time", on: clocksGoBackNight, nightShift, .elapsed),
            clockChangeRow("Clocks go back, by the clock", on: clocksGoBackNight, nightShift, .byTheClock),
            clockChangeRow("Clocks go forward, real time", on: clocksGoForwardNight, nightShift, .elapsed),
            clockChangeRow("End time skipped", on: clocksGoForwardNight, skippedEndShift[0], .elapsed),
        ]
    }

    private static func clockChangeRow(
        _ title: String,
        on night: Date,
        _ span: TimeSpan,
        _ hourCounting: TimesheetSettings.HourCounting
    ) -> ClockChangeRow {
        ClockChangeRow(
            id: title,
            item: TimelineResolver.resolve([span])[0],
            workday: Workday(date: night, calendar: newYorkSettings.calendar),
            hourCounting: hourCounting
        )
    }

    private static func newYorkNoon(month: Int, day: Int) -> Date {
        let components = DateComponents(year: 2026, month: month, day: day, hour: 12)
        return newYorkSettings.calendar.date(from: components) ?? .now
    }

    // MARK: - Helpers

    private static func span(
        _ kind: SpanKind,
        from start: (hour: Int, minute: Int),
        to end: (hour: Int, minute: Int),
        isEnabled: Bool = true
    ) -> TimeSpan {
        TimeSpan(
            kind: kind,
            start: TimeOfDay(hour: start.hour, minute: start.minute),
            end: TimeOfDay(hour: end.hour, minute: end.minute),
            isEnabled: isEnabled
        )
    }
}
#endif
