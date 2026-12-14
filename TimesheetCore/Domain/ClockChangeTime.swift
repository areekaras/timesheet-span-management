import Foundation

// A start or end time in the hour of a clock change: skipped when the clocks
// go forward, or happening twice when they go back. countedAs is the moment
// the timesheet uses for it.
public struct ClockChangeTime: Equatable, Sendable {
    public enum Kind: Sendable {
        case skipped
        case repeated
    }

    public enum Boundary: Sendable {
        case start
        case end
    }

    public let kind: Kind
    public let boundary: Boundary
    public let countedAs: Date
}
