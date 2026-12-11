import SwiftUI
import TimesheetCore

struct SpanEditorView: View {
    let isNew: Bool
    let onSave: (TimeSpan) -> Void

    @State private var draft: TimeSpan
    @State private var isSaving = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.calendar) private var calendar

    init(
        span: TimeSpan,
        isNew: Bool,
        onSave: @escaping (TimeSpan) -> Void
    ) {
        _draft = State(initialValue: span)
        self.isNew = isNew
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                typePicker
                timesSection
                Toggle("Enabled", isOn: $draft.isEnabled)
            }
            .navigationTitle(isNew ? "New span" : "Edit span")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarContent }
        }
    }

    // MARK: - Parts

    private var typePicker: some View {
        Picker("Type", selection: $draft.kind) {
            ForEach(SpanKind.allCases, id: \.self) { kind in
                Label(kind.title, systemImage: kind.systemImage)
                    .tag(kind)
            }
        }
    }

    private var timesSection: some View {
        Section {
            timeField("Start", \.start)
            timeField("End", \.end)
        } footer: {
            if let hint {
                Text(hint)
            }
        }
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Cancel") { dismiss() }
        }
        ToolbarItem(placement: .confirmationAction) {
            Button("Save") {
                guard !isSaving else { return }
                isSaving = true
                onSave(draft)
                dismiss()
            }
            .disabled(isSaving)
        }
    }

    // MARK: - Validation hint

    private var hint: LocalizedStringKey? {
        guard let start = draft.start, let end = draft.end else {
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

    @ViewBuilder
    private func timeField(
        _ title: LocalizedStringKey,
        _ keyPath: WritableKeyPath<TimeSpan, TimeOfDay?>
    ) -> some View {
        Toggle(title, isOn: isSetBinding(keyPath))
        if draft[keyPath: keyPath] != nil {
            DatePicker(
                title,
                selection: timeBinding(keyPath),
                displayedComponents: .hourAndMinute
            )
            .labelsHidden()
        }
    }

    private func isSetBinding(_ keyPath: WritableKeyPath<TimeSpan, TimeOfDay?>) -> Binding<Bool> {
        Binding(
            get: { draft[keyPath: keyPath] != nil },
            set: { draft[keyPath: keyPath] = $0 ? TimeOfDay(hour: 9, minute: 0) : nil }
        )
    }

    private func timeBinding(_ keyPath: WritableKeyPath<TimeSpan, TimeOfDay?>) -> Binding<Date> {
        Binding(
            get: {
                let time = draft[keyPath: keyPath]
                let date = calendar.date(
                    bySettingHour: time?.hour ?? 9,
                    minute: time?.minute ?? 0,
                    second: 0,
                    of: .now
                )
                return date ?? .now
            },
            set: { draft[keyPath: keyPath] = TimeOfDay(date: $0, calendar: calendar) }
        )
    }
}

#if DEBUG
#Preview("Edit overnight span") {
    SpanEditorView(
        span: SampleTimesheet.rowStates[0],
        isNew: false,
        onSave: { _ in }
    )
}

#Preview("Missing end time") {
    SpanEditorView(
        span: TimeSpan(kind: .lunch, start: TimeOfDay(hour: 12, minute: 0), end: nil),
        isNew: true,
        onSave: { _ in }
    )
}
#endif
