import SwiftUI
import TimesheetCore

struct SkippedTimeLabel: View {
    let skipped: SkippedTime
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
        switch skipped.boundary {
        case .start:
            Text(
                "The start time didn't exist on this night because the clocks went forward. It's counted from \(skipped.readAs, format: TimesheetFormat.time(in: timeZone)).",
                comment: "Hint when a span starts in the hour skipped by daylight saving time. The value is the time used instead, such as 3:30 AM."
            )
        case .end:
            Text(
                "The end time didn't exist on this night because the clocks went forward. It's counted until \(skipped.readAs, format: TimesheetFormat.time(in: timeZone)).",
                comment: "Hint when a span ends in the hour skipped by daylight saving time. The value is the time used instead, such as 3:30 AM."
            )
        }
    }
}
