import SwiftUI
import TimesheetCore

@main
struct AtlasApp: App {
    @State private var viewModel = TimesheetViewModel(
        workdayDate: .now,
        spans: AtlasApp.initialSpans,
        settings: AtlasApp.timesheetSettings
    )

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                TimesheetView(viewModel: viewModel)
            }
        }
    }

    // Until settings come from the employer, the device's time zone stands in
    // for where the work happens.
    private static let timesheetSettings = TimesheetSettings(
        workTimeZone: .current,
        hourCounting: .elapsed
    )

    private static var initialSpans: [TimeSpan] {
        #if DEBUG
        SampleTimesheet.overnightShift
        #else
        []
        #endif
    }
}
