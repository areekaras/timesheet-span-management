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
                Label(
                    "Total excludes ^[\(summary.invalidSpanCount) invalid span](inflect: true)",
                    systemImage: "exclamationmark.triangle.fill"
                )
                .foregroundStyle(.red)
                .font(.subheadline)
            }
        }
    }
}
