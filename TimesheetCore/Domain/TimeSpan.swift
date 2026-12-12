import Foundation

public struct TimeSpan: Identifiable, Hashable, Sendable {
    public let id: UUID
    public var kind: SpanKind
    public var start: TimeOfDay?
    public var end: TimeOfDay?
    public var isEnabled: Bool

    public init(
        id: UUID = UUID(),
        kind: SpanKind,
        start: TimeOfDay?,
        end: TimeOfDay?,
        isEnabled: Bool = true
    ) {
        self.id = id
        self.kind = kind
        self.start = start
        self.end = end
        self.isEnabled = isEnabled
    }

    public var suggestedStart: TimeOfDay {
        end?.adding(minutes: -TimeOfDay.minutesPerHour) ?? .defaultSpanStart
    }

    public var suggestedEnd: TimeOfDay {
        (start ?? .defaultSpanStart).adding(minutes: TimeOfDay.minutesPerHour)
    }
}
