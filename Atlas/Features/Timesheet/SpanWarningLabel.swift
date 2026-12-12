import SwiftUI
import TimesheetCore

struct SpanWarningLabel: View {
    let warning: SpanWarning

    var body: some View {
        Label(warning.message, systemImage: "exclamationmark.triangle")
            .foregroundStyle(.orange)
    }
}
