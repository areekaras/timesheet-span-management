import SwiftUI
import TimesheetCore

struct ClockChangeLabel: View {
    let minutes: Int
    let hourCounting: TimesheetSettings.HourCounting

    var body: some View {
        Label {
            message
        } icon: {
            Image(systemName: "clock.arrow.2.circlepath")
        }
        .foregroundStyle(.secondary)
    }

    private var message: Text {
        let amount = TimesheetFormat.duration(minutes: abs(minutes))
        let wentBack = minutes > 0
        switch (wentBack, hourCounting) {
        case (true, .elapsed):
            return Text(
                "The clocks went back \(amount) during this span, so you worked \(amount) more than the times show.",
                comment: "Note on a span that crosses the end of daylight saving time. Both values are the size of the clock change, such as 1 hr."
            )
        case (true, .byTheClock):
            return Text(
                "The clocks went back \(amount) during this span. Your company counts the times shown, not the extra time.",
                comment: "Note on a span that crosses the end of daylight saving time. The value is the size of the clock change, such as 1 hr."
            )
        case (false, .elapsed):
            return Text(
                "The clocks went forward \(amount) during this span, so you worked \(amount) less than the times show.",
                comment: "Note on a span that crosses the start of daylight saving time. Both values are the size of the clock change, such as 1 hr."
            )
        case (false, .byTheClock):
            return Text(
                "The clocks went forward \(amount) during this span. Your company counts the times shown, as if no time was lost.",
                comment: "Note on a span that crosses the start of daylight saving time. The value is the size of the clock change, such as 1 hr."
            )
        }
    }
}
