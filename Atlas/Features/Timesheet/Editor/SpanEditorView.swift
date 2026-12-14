import SwiftUI
import TimesheetCore

struct SpanEditorView: View {
    let isNew: Bool
    let viewModel: TimesheetViewModel

    @State private var draft: TimeSpan
    @State private var isSaving = false
    @Environment(\.dismiss) private var dismiss

    init(
        span: TimeSpan,
        isNew: Bool,
        viewModel: TimesheetViewModel
    ) {
        _draft = State(initialValue: span)
        self.isNew = isNew
        self.viewModel = viewModel
    }

    var body: some View {
        NavigationStack {
            Form {
                WorkTimeZoneSection(workTimeZone: viewModel.settings.workTimeZone)
                typePicker
                SpanTimesSection(
                    span: $draft,
                    preview: viewModel.preview(draft),
                    workday: viewModel.workday,
                    movedSpanCount: viewModel.spansMovedToAnotherDay(by: draft),
                    hourCounting: viewModel.settings.hourCounting
                )
                Toggle("Enabled", isOn: $draft.isEnabled)
            }
            .navigationTitle(isNew ? "New span" : "Edit span")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarContent }
        }
        .workTimeZone(of: viewModel.settings)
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

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Cancel") { dismiss() }
        }
        ToolbarItem(placement: .confirmationAction) {
            Button("Save") {
                guard !isSaving else { return }
                isSaving = true
                if isNew {
                    viewModel.add(draft)
                } else {
                    viewModel.update(draft)
                }
                dismiss()
            }
            .disabled(isSaving)
        }
    }
}

#if DEBUG
#Preview("Edit overnight span") {
    SpanEditorView(
        span: SampleTimesheet.overnightShift[2],
        isNew: false,
        viewModel: TimesheetViewModel(
            workdayDate: .now,
            spans: SampleTimesheet.overnightShift,
            settings: SampleTimesheet.settings
        )
    )
}

#Preview("End time skipped (New York)") {
    SpanEditorView(
        span: SampleTimesheet.skippedEndShift[0],
        isNew: false,
        viewModel: SampleTimesheet.newYorkTimesheet(
            on: SampleTimesheet.clocksGoForwardNight,
            spans: SampleTimesheet.skippedEndShift,
            hourCounting: .elapsed
        )
    )
}

#Preview("Missing end time") {
    SpanEditorView(
        span: TimeSpan(kind: .lunch, start: TimeOfDay(hour: 12, minute: 0), end: nil),
        isNew: true,
        viewModel: TimesheetViewModel(workdayDate: .now, settings: SampleTimesheet.settings)
    )
}
#endif
