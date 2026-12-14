import SwiftUI
import TimesheetCore

struct ClockChangeTimeLabel: View {
    let time: ClockChangeTime
    @Environment(\.timeZone) private var timeZone

    var body: some View {
        Label {
            message
        } icon: {
            Image(systemName: "clock.badge.exclamationmark")
        }
        .foregroundStyle(.orange)
    }

    private var message: Text {
        let counted = time.countedAs
        let format = TimesheetFormat.time(in: timeZone)
        switch (time.kind, time.boundary) {
        case (.skipped, .start):
            return Text(
                "The start time didn't exist on this night because the clocks went forward. It's counted from \(counted, format: format).",
                comment: "Hint when a span starts in the hour skipped by daylight saving time. The value is the time used instead, such as 3:30 AM."
            )
        case (.skipped, .end):
            return Text(
                "The end time didn't exist on this night because the clocks went forward. It's counted until \(counted, format: format).",
                comment: "Hint when a span ends in the hour skipped by daylight saving time. The value is the time used instead, such as 3:30 AM."
            )
        case (.repeated, .start):
            return Text(
                "The start time happens twice on this night because the clocks went back. It's counted as the first \(counted, format: format), before the change. If you meant the second one, ask your manager to correct it.",
                comment: "Hint when a span starts in the hour repeated at the end of daylight saving time. The value is that time, such as 1:30 AM."
            )
        case (.repeated, .end):
            return Text(
                "The end time happens twice on this night because the clocks went back. It's counted as the first \(counted, format: format), before the change. If you meant the second one, ask your manager to correct it.",
                comment: "Hint when a span ends in the hour repeated at the end of daylight saving time. The value is that time, such as 1:30 AM."
            )
        }
    }
}
