import SwiftUI
import TimesheetCore

struct TimesheetView: View {
    @Bindable var viewModel: TimesheetViewModel
    @State private var editor: EditorTarget?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    DatePicker(
                        "Workday",
                        selection: $viewModel.workdayDate,
                        displayedComponents: .date
                    )
                    SummaryView(summary: viewModel.summary)
                }

                Section {
                    ForEach(viewModel.resolvedSpans) { item in
                        Button {
                            editor = EditorTarget(span: item.span, isNew: false)
                        } label: {
                            SpanRow(item: item, workday: viewModel.workday)
                        }
                        .buttonStyle(.plain)
                        .swipeActions(edge: .leading) {
                            Button(item.span.isEnabled ? "Disable" : "Enable") {
                                viewModel.setEnabled(!item.span.isEnabled, forSpanWithID: item.id)
                            }
                            .tint(.orange)
                        }
                    }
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
            .overlay {
                if viewModel.spans.isEmpty {
                    ContentUnavailableView(
                        "No spans",
                        systemImage: "clock",
                        description: Text("Add a work or break span.")
                    )
                }
            }
            .navigationTitle("Timesheet")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { EditButton() }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Add span", systemImage: "plus") {
                        editor = EditorTarget(span: viewModel.makeNextSpan(), isNew: true)
                    }
                }
            }
            .sheet(item: $editor) { target in
                SpanEditorView(span: target.span, isNew: target.isNew) { saved in
                    if target.isNew {
                        viewModel.add(saved)
                    } else {
                        viewModel.update(saved)
                    }
                }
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
    TimesheetView(
        viewModel: TimesheetViewModel(
            workdayDate: .now,
            spans: SampleTimesheet.overnightShift
        )
    )
}

#Preview("Empty") {
    TimesheetView(viewModel: TimesheetViewModel(workdayDate: .now))
}
#endif
