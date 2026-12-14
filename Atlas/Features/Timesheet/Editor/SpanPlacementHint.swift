import SwiftUI
import TimesheetCore

struct SpanPlacementHint: View {
    let placement: Result<Placement, SpanIssue>
    let workday: Workday
    @Environment(\.timeZone) private var timeZone

    var body: some View {
        switch placement {
        case .failure(let issue):
            Text(issue.message)
        case .success(let placement) where placement.endDayOffset > 0:
            if let start = workday.date(atMinute: placement.startMinute),
               let end = workday.date(atMinute: placement.endMinute) {
                if placement.startDayOffset == placement.endDayOffset {
                    Text(
                        "On \(start, format: TimesheetFormat.day(in: timeZone))",
                        comment: "Editor hint: the span falls on a later day than the workday. The value is that day."
                    )
                } else {
                    Text(rangeFrom: start, to: end, format: TimesheetFormat.day(in: timeZone))
                }
            }
        case .success:
            EmptyView()
        }
    }
}
