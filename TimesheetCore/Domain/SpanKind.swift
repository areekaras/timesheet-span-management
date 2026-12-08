public enum SpanKind: String, CaseIterable, Sendable {
    case work
    case lunch
    case paidBreak

    public var countsAsWork: Bool { self == .work }
}
