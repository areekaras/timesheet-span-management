import SwiftUI

// Shown only when the phone is in another time zone, for example while
// travelling, so the user knows which clock to type times from.
struct WorkTimeZoneSection: View {
    let workTimeZone: TimeZone
    var phoneTimeZone: TimeZone = .autoupdatingCurrent
    @Environment(\.locale) private var locale

    var body: some View {
        if workTimeZone.identifier != phoneTimeZone.identifier {
            Section {
                Label {
                    Text(
                        "Times on this timesheet are in \(name(of: workTimeZone)). Your phone is set to \(name(of: phoneTimeZone)).",
                        comment: "Notice when the phone's time zone differs from the work time zone. The first value is the work time zone's name, the second is the phone's."
                    )
                } icon: {
                    Image(systemName: "globe")
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }
        }
    }

    private func name(of timeZone: TimeZone) -> String {
        timeZone.localizedName(for: .generic, locale: locale) ?? timeZone.identifier
    }
}

#if DEBUG
#Preview("Travelling: work in India, phone in Dubai") {
    List {
        WorkTimeZoneSection(
            workTimeZone: TimeZone(identifier: "Asia/Kolkata") ?? .gmt,
            phoneTimeZone: TimeZone(identifier: "Asia/Dubai") ?? .gmt
        )
    }
}
#endif
