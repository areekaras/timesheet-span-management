import SwiftUI
import TimesheetCore

@main
struct AtlasApp: App {
    @State private var viewModel = AtlasApp.makeViewModel()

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

    private static func makeViewModel() -> TimesheetViewModel {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains(SampleTimesheet.dstDemoArgument) {
            return SampleTimesheet.newYorkTimesheet(
                on: SampleTimesheet.clocksGoBackNight,
                spans: SampleTimesheet.newYorkNightShift,
                hourCounting: .elapsed
            )
        }
        #endif
        return TimesheetViewModel(
            workdayDate: .now,
            spans: initialSpans,
            settings: timesheetSettings
        )
    }

    private static var initialSpans: [TimeSpan] {
        #if DEBUG
        SampleTimesheet.overnightShift
        #else
        []
        #endif
    }
}
