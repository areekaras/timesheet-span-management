import SwiftUI
import TimesheetCore

struct SpanListSection: View {
    let viewModel: TimesheetViewModel
    @Binding var editor: EditorTarget?

    var body: some View {
        if viewModel.spans.isEmpty {
            Section {
                ContentUnavailableView(
                    "No spans",
                    systemImage: "clock",
                    description: Text("Add a work or break span.")
                )
            }
        } else {
            Section {
                ForEach(viewModel.resolvedSpans, content: row)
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
    }

    private func row(_ item: ResolvedSpan) -> some View {
        Button {
            editor = EditorTarget(span: item.span, isNew: false)
        } label: {
            SpanRow(
                item: item,
                workday: viewModel.workday,
                hourCounting: viewModel.settings.hourCounting
            )
        }
        .buttonStyle(.plain)
        .swipeActions(edge: .leading) {
            Button(item.span.isEnabled ? "Disable" : "Enable") {
                viewModel.setEnabled(!item.span.isEnabled, forSpanWithID: item.id)
            }
            .tint(.orange)
        }
    }
}
