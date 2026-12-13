public struct TimesheetSummary: Equatable, Sendable {
    public let workedMinutes: Int
    public let breakMinutes: Int
    public let invalidSpanCount: Int

    public var isComplete: Bool { invalidSpanCount == 0 }

    public init(
        resolved: [ResolvedSpan],
        minutes: (Placement) -> Int
    ) {
        var worked = 0
        var breaks = 0
        var invalid = 0
        for item in resolved where item.span.isEnabled {
            switch item.placement {
            case .success(let placement) where item.span.kind.countsAsWork:
                worked += minutes(placement)
            case .success(let placement):
                breaks += minutes(placement)
            case .failure:
                invalid += 1
            }
        }
        workedMinutes = worked
        breakMinutes = breaks
        invalidSpanCount = invalid
    }
}
