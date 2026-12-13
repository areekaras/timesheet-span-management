import SwiftUI
import TimesheetCore

struct SpanTimesSection: View {
    @Binding var span: TimeSpan
    let preview: ResolvedSpan
    let workday: Workday
    let movedSpanCount: Int
    let hourCounting: TimesheetSettings.HourCounting
    @Environment(\.calendar) private var calendar

    var body: some View {
        Section {
            timeField("Start", \.start)
            timeField("End", \.end)
        } footer: {
            VStack(alignment: .leading, spacing: 4) {
                SpanPlacementHint(placement: preview.placement, workday: workday)
                if let warning = preview.warning {
                    SpanWarningLabel(warning: warning)
                }
                if movedSpanCount > 0 {
                    MovedSpansLabel(count: movedSpanCount)
                }
                if case .success(let placement) = preview.placement {
                    ForEach(workday.skippedTimes(of: placement), id: \.boundary) { skipped in
                        SkippedTimeLabel(skipped: skipped)
                    }
                    let clockChange = workday.clockChangeMinutes(of: placement)
                    if clockChange != 0 {
                        ClockChangeLabel(minutes: clockChange, hourCounting: hourCounting)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func timeField(
        _ title: LocalizedStringKey,
        _ keyPath: WritableKeyPath<TimeSpan, TimeOfDay?>
    ) -> some View {
        Toggle(title, isOn: $span[isSet: keyPath])
        if span[keyPath: keyPath] != nil {
            DatePicker(
                title,
                selection: $span[date: keyPath, calendar: calendar],
                displayedComponents: .hourAndMinute
            )
            .labelsHidden()
        }
    }
}

// Subscripts instead of Binding(get:set:): closure bindings allocate on
// every body run and SwiftUI cannot compare them.
private extension TimeSpan {
    subscript(isSet keyPath: WritableKeyPath<TimeSpan, TimeOfDay?>) -> Bool {
        get { self[keyPath: keyPath] != nil }
        set { self[keyPath: keyPath] = newValue ? suggestedTime(for: keyPath) : nil }
    }

    func suggestedTime(for keyPath: WritableKeyPath<TimeSpan, TimeOfDay?>) -> TimeOfDay {
        keyPath == \.start ? suggestedStart : suggestedEnd
    }

    subscript(
        date keyPath: WritableKeyPath<TimeSpan, TimeOfDay?>,
        calendar calendar: Calendar
    ) -> Date {
        get {
            let time = self[keyPath: keyPath] ?? .defaultSpanStart
            let date = calendar.date(
                bySettingHour: time.hour,
                minute: time.minute,
                second: 0,
                of: .now
            )
            return date ?? .now
        }
        set { self[keyPath: keyPath] = TimeOfDay(date: newValue, calendar: calendar) }
    }
}
