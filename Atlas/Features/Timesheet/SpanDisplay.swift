import SwiftUI
import TimesheetCore

extension SpanKind {
    var title: LocalizedStringKey {
        switch self {
        case .work: "Work"
        case .lunch: "Lunch"
        case .paidBreak: "Paid break"
        }
    }

    var systemImage: String {
        switch self {
        case .work: "briefcase.fill"
        case .lunch: "fork.knife"
        case .paidBreak: "cup.and.saucer.fill"
        }
    }

    var tint: Color {
        switch self {
        case .work: .blue
        case .lunch: .orange
        case .paidBreak: .green
        }
    }
}

extension SpanIssue {
    var message: LocalizedStringKey {
        switch self {
        case .missingTime: "Start or end time is missing. Excluded from totals."
        case .equalStartAndEnd: "Start and end are equal, so the length is ambiguous. Excluded from totals."
        }
    }
}
