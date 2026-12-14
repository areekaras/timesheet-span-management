import SwiftUI

struct MovedSpansLabel: View {
    let count: Int

    var body: some View {
        Label {
            Text(
                "Moves ^[\(count) later span](inflect: true) to another day.",
                comment: "Editor hint: saving moves this many later spans to a different date."
            )
        } icon: {
            Image(systemName: "calendar.badge.exclamationmark")
        }
        .foregroundStyle(.orange)
    }
}
