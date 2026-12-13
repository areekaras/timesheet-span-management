import SwiftUI
import TimesheetCore

struct SpanRow: View {
    let item: ResolvedSpan
    let workday: Workday
    let hourCounting: TimesheetSettings.HourCounting
    @Environment(\.timeZone) private var timeZone

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            icon
            VStack(alignment: .leading, spacing: 4) {
                header
                details
            }
            Spacer(minLength: 8)
            duration
        }
        .opacity(item.span.isEnabled ? 1 : 0.5)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    // MARK: - Parts

    private var icon: some View {
        Image(systemName: item.span.kind.systemImage)
            .foregroundStyle(item.span.kind.tint)
            .accessibilityHidden(true)
    }

    private var header: some View {
        HStack {
            Text(item.span.kind.title)
                .font(.headline)
            if !item.span.isEnabled {
                Text("Disabled")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder
    private var duration: some View {
        if case .success(let placement) = item.placement {
            Text(TimesheetFormat.duration(minutes: hourCounting.minutes(of: placement, on: workday)))
                .monospacedDigit()
                .foregroundStyle(.secondary)
        }
    }

    @ViewBuilder
    private var details: some View {
        switch item.placement {
        case .success(let placement):
            if let start = workday.date(atMinute: placement.startMinute),
               let end = workday.date(atMinute: placement.endMinute) {
                Text(rangeFrom: start, to: end, format: TimesheetFormat.time(in: timeZone))
                    .monospacedDigit()
                Text(rangeFrom: start, to: end, format: TimesheetFormat.day(in: timeZone))
                    .font(.caption)
                    .foregroundStyle(placement.endDayOffset > 0 ? .orange : .secondary)
            }
            if let warning = item.warning {
                SpanWarningLabel(warning: warning)
                    .font(.caption)
            }
            ForEach(workday.skippedTimes(of: placement), id: \.boundary) { skipped in
                SkippedTimeLabel(skipped: skipped)
                    .font(.caption)
            }
            let clockChange = workday.clockChangeMinutes(of: placement)
            if clockChange != 0 {
                ClockChangeLabel(minutes: clockChange, hourCounting: hourCounting)
                    .font(.caption)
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
        SpanRow(
            item: item,
            workday: Workday(date: .now, calendar: SampleTimesheet.settings.calendar),
            hourCounting: SampleTimesheet.settings.hourCounting
        )
    }
}

#Preview("Clock changes in New York") {
    List(SampleTimesheet.clockChangeRows) { row in
        Section(row.id) {
            SpanRow(item: row.item, workday: row.workday, hourCounting: row.hourCounting)
        }
    }
    .workTimeZone(of: SampleTimesheet.newYorkSettings)
}
#endif
