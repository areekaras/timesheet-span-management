import SwiftUI
import TimesheetCore

struct SpanTimesSection: View {
    @Binding var span: TimeSpan
    @Environment(\.calendar) private var calendar

    var body: some View {
        Section {
            timeField("Start", \.start)
            timeField("End", \.end)
        } footer: {
            if let hint {
                Text(hint)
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

    private var hint: LocalizedStringKey? {
        guard let start = span.start, let end = span.end else {
            return "A span without both times is kept but excluded from totals."
        }
        if start == end {
            return "Equal start and end times are ambiguous and excluded from totals."
        }
        if end < start {
            return "Ends on the next day."
        }
        return nil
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
