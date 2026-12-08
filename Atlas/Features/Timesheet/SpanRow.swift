import SwiftUI
import TimesheetCore

struct SpanRow: View {
    let item: ResolvedSpan
    let workday: Workday

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Image(systemName: item.span.kind.systemImage)
                .foregroundStyle(item.span.kind.tint)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(item.span.kind.title).font(.headline)
                    if !item.span.isEnabled {
                        Text("Disabled")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                details
            }

            Spacer(minLength: 8)

            if case .success(let placement) = item.placement {
                Text(TimesheetFormat.duration(minutes: placement.durationMinutes))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
        }
        .opacity(item.span.isEnabled ? 1 : 0.5)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var details: some View {
        switch item.placement {
        case .success(let placement):
            if let start = workday.date(atMinute: placement.startMinute),
               let end = workday.date(atMinute: placement.endMinute) {
                Text("\(start, format: TimesheetFormat.time) to \(end, format: TimesheetFormat.time)")
                    .monospacedDigit()
                Text("\(start, format: TimesheetFormat.day) to \(end, format: TimesheetFormat.day)")
                    .font(.caption)
                    .foregroundStyle(placement.endDayOffset > 0 ? .orange : .secondary)
            }
        case .failure(let issue):
            Label(issue.message, systemImage: "exclamationmark.triangle.fill")
                .font(.subheadline)
                .foregroundStyle(.red)
        }
    }
}

#if DEBUG
#Preview("Valid, overnight, disabled and invalid") {
    List(TimelineResolver.resolve(SampleTimesheet.rowStates)) { item in
        SpanRow(item: item, workday: Workday(date: .now, calendar: .current))
    }
}
#endif
