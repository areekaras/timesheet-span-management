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
