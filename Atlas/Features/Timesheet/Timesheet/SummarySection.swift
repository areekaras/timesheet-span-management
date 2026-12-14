import SwiftUI
import TimesheetCore

struct SummarySection: View {
    @Binding var workdayDate: Date
    let summary: TimesheetSummary

    var body: some View {
        Section {
            DatePicker(
                "Workday",
                selection: $workdayDate,
                displayedComponents: .date
            )
            LabeledContent("Worked") {
                Text(TimesheetFormat.duration(minutes: summary.workedMinutes))
                    .font(.headline)
                    .monospacedDigit()
            }
            LabeledContent("Breaks") {
                Text(TimesheetFormat.duration(minutes: summary.breakMinutes))
                    .monospacedDigit()
            }
            if !summary.isComplete {
                Label {
                    Text(
                        "Total excludes ^[\(summary.invalidSpanCount) invalid span](inflect: true)",
                        comment: "Warning under the totals. The number is how many spans are left out."
                    )
                } icon: {
                    Image(systemName: "exclamationmark.triangle.fill")
                }
                .foregroundStyle(.red)
                .font(.subheadline)
            }
        }
    }
}
