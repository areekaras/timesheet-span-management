import Foundation

public enum SpanIssue: Error, Equatable, Sendable {
    case missingTime
    case equalStartAndEnd
}

/// A span placed on the workday timeline, in minutes from 00:00 of the workday.
public struct Placement: Equatable, Sendable {
    public let startMinute: Int
    public let endMinute: Int

    public var durationMinutes: Int { endMinute - startMinute }
    public var startDayOffset: Int { startMinute / TimeOfDay.minutesPerDay }
    public var endDayOffset: Int { endMinute / TimeOfDay.minutesPerDay }
}

public struct ResolvedSpan: Identifiable, Equatable, Sendable {
    public let span: TimeSpan
    public let placement: Result<Placement, SpanIssue>

    public var id: TimeSpan.ID { span.id }

    public var warning: SpanWarning? {
        guard case .success(let placement) = placement else { return nil }

        if span.kind.countsAsWork {
            return placement.durationMinutes > SpanWarning.longWorkMinutes ? .longWork : nil
        }
        return placement.durationMinutes > SpanWarning.longBreakMinutes ? .longBreak : nil
    }
}
