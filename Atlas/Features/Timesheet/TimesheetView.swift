import SwiftUI
import TimesheetCore

struct TimesheetView: View {
    @Bindable var viewModel: TimesheetViewModel
    @State private var editor: EditorTarget?

    var body: some View {
        List {
            summarySection
            spansSection
        }
        .overlay { emptyState }
        .navigationTitle("Timesheet")
        .toolbar { toolbarContent }
        .sheet(item: $editor, content: editorSheet)
    }

    // MARK: - Sections

    private var summarySection: some View {
        Section {
            DatePicker(
                "Workday",
                selection: $viewModel.workdayDate,
                displayedComponents: .date
            )
            SummaryView(summary: viewModel.summary)
        }
    }

    private var spansSection: some View {
        Section {
            ForEach(viewModel.resolvedSpans, content: spanRow)
                .onDelete { viewModel.removeSpans(atOffsets: $0) }
                .onMove { viewModel.moveSpans(fromOffsets: $0, toOffset: $1) }
        } header: {
            Text("Spans in order")
        } footer: {
            Text(
                "Spans are read top to bottom. A span that starts earlier than the previous one ended continues on the next day."
            )
        }
    }

    private func spanRow(_ item: ResolvedSpan) -> some View {
        Button {
            editor = EditorTarget(span: item.span, isNew: false)
        } label: {
            SpanRow(item: item, workday: viewModel.workday)
        }
        .buttonStyle(.plain)
        .swipeActions(edge: .leading) {
            toggleEnabledButton(for: item.span)
        }
    }

    private func toggleEnabledButton(for span: TimeSpan) -> some View {
        Button(span.isEnabled ? "Disable" : "Enable") {
            viewModel.setEnabled(!span.isEnabled, forSpanWithID: span.id)
        }
        .tint(.orange)
    }

    @ViewBuilder
    private var emptyState: some View {
        if viewModel.spans.isEmpty {
            ContentUnavailableView(
                "No spans",
                systemImage: "clock",
                description: Text("Add a work or break span.")
            )
        }
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            EditButton()
        }
        ToolbarItem(placement: .topBarTrailing) {
            Button("Add span", systemImage: "plus") {
                editor = EditorTarget(span: viewModel.makeNextSpan(), isNew: true)
            }
        }
    }

    private func editorSheet(for target: EditorTarget) -> some View {
        SpanEditorView(span: target.span, isNew: target.isNew) { saved in
            if target.isNew {
                viewModel.add(saved)
            } else {
                viewModel.update(saved)
            }
        }
    }
}

private struct EditorTarget: Identifiable {
    let span: TimeSpan
    let isNew: Bool
    var id: TimeSpan.ID { span.id }
}

private struct SummaryView: View {
    let summary: TimesheetSummary

    var body: some View {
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

#if DEBUG
#Preview("Overnight shift") {
    NavigationStack {
        TimesheetView(
            viewModel: TimesheetViewModel(
                workdayDate: .now,
                spans: SampleTimesheet.overnightShift
            )
        )
    }
}

#Preview("Empty") {
    NavigationStack {
        TimesheetView(viewModel: TimesheetViewModel(workdayDate: .now))
    }
}
#endif
