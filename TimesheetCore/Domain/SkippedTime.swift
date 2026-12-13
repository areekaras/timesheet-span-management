import Foundation

// A start or end time that did not exist because the clocks went forward,
// and the moment it was read as instead.
public struct SkippedTime: Equatable, Sendable {
    public enum Boundary: Sendable {
        case start
        case end
    }

    public let boundary: Boundary
    public let readAs: Date
}
