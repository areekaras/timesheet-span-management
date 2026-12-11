import SwiftUI
import TimesheetCore

struct SpanEditorView: View {
    let isNew: Bool
    let onSave: (TimeSpan) -> Void

    @State private var draft: TimeSpan
    @State private var isSaving = false
    @Environment(\.dismiss) private var dismiss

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
                SpanTimesSection(span: $draft)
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
