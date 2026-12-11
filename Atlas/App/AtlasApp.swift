import SwiftUI
import TimesheetCore

@main
struct AtlasApp: App {
    @State private var viewModel = TimesheetViewModel(
        workdayDate: .now,
        spans: AtlasApp.initialSpans
    )

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                TimesheetView(viewModel: viewModel)
            }
        }
    }

    private static var initialSpans: [TimeSpan] {
        #if DEBUG
        SampleTimesheet.overnightShift
        #else
        []
        #endif
    }
}
