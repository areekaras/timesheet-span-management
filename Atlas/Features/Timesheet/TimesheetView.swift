import SwiftUI
import TimesheetCore

struct TimesheetView: View {
    @Bindable var viewModel: TimesheetViewModel
    @State private var editor: EditorTarget?

    var body: some View {
        List {
            WorkTimeZoneSection(workTimeZone: viewModel.settings.workTimeZone)
            SummarySection(
                workdayDate: $viewModel.workdayDate,
                summary: viewModel.summary
            )
            SpanListSection(viewModel: viewModel, editor: $editor)
        }
        .navigationTitle("Timesheet")
        .toolbar { toolbarContent }
        .sheet(item: $editor, content: editorSheet)
        .workTimeZone(of: viewModel.settings)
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
        SpanEditorView(span: target.span, isNew: target.isNew, viewModel: viewModel)
    }
}

struct EditorTarget: Identifiable {
    let span: TimeSpan
    let isNew: Bool
    var id: TimeSpan.ID { span.id }
}

#if DEBUG
#Preview("Overnight shift") {
    NavigationStack {
        TimesheetView(
            viewModel: TimesheetViewModel(
                workdayDate: .now,
                spans: SampleTimesheet.overnightShift,
                settings: SampleTimesheet.settings
            )
        )
    }
}

#Preview("Empty") {
    NavigationStack {
        TimesheetView(viewModel: TimesheetViewModel(workdayDate: .now, settings: SampleTimesheet.settings))
    }
}
#endif
