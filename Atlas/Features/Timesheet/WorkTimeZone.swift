import SwiftUI
import TimesheetCore

extension View {
    // Times are shown and picked in the work time zone, not the phone's, so a
    // timesheet reads the same wherever the employee opens it.
    func workTimeZone(of settings: TimesheetSettings) -> some View {
        environment(\.timeZone, settings.workTimeZone)
            .environment(\.calendar, settings.calendar)
    }
}
