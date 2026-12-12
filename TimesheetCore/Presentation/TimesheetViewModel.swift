import Foundation
import Observation

@MainActor
@Observable
public final class TimesheetViewModel {
    public var workdayDate: Date
    public private(set) var spans: [TimeSpan] {
        didSet { recalculate() }
    }
    public private(set) var resolvedSpans: [ResolvedSpan] = []
    public private(set) var summary = TimesheetSummary(resolved: [])
    private let calendar: Calendar

    public init(
        workdayDate: Date,
        spans: [TimeSpan] = [],
        calendar: Calendar = .current
    ) {
        self.workdayDate = workdayDate
        self.spans = spans
        self.calendar = calendar
        recalculate()
    }

    public var workday: Workday { Workday(date: workdayDate, calendar: calendar) }

    public func makeNextSpan() -> TimeSpan {
        let start = spans.last?.end ?? .defaultSpanStart
        let end = start.adding(minutes: TimeOfDay.minutesPerHour)
        return TimeSpan(kind: .work, start: start, end: end)
    }

    // Resolves the whole list with the draft in place, because where a span
    // lands depends on the spans before it, not only on its own times.
    public func preview(_ draft: TimeSpan) -> ResolvedSpan {
        var candidate = spans
        let index: Int
        if let existing = candidate.firstIndex(where: { $0.id == draft.id }) {
            candidate[existing] = draft
            index = existing
        } else {
            candidate.append(draft)
            index = candidate.endIndex - 1
        }
        return TimelineResolver.resolve(candidate)[index]
    }

    public func add(_ span: TimeSpan) {
        guard !spans.contains(where: { $0.id == span.id }) else { return }
        spans.append(span)
    }

    public func update(_ span: TimeSpan) {
        guard let index = spans.firstIndex(where: { $0.id == span.id }) else { return }
        spans[index] = span
    }

    public func setEnabled(
        _ isEnabled: Bool,
        forSpanWithID id: TimeSpan.ID
    ) {
        guard let index = spans.firstIndex(where: { $0.id == id }) else { return }
        spans[index].isEnabled = isEnabled
    }

    // Offsets refer to the rows on screen, which are `resolvedSpans`, so they are
    // looked up in that same list before removing by id.
    public func removeSpans(atOffsets offsets: IndexSet) {
        let rows = resolvedSpans
        let ids = Set(offsets.compactMap { rows.indices.contains($0) ? rows[$0].id : nil })
        spans.removeAll { ids.contains($0.id) }
    }

    public func moveSpans(
        fromOffsets source: IndexSet,
        toOffset destination: Int
    ) {
        let moving = source.compactMap { spans.indices.contains($0) ? spans[$0] : nil }
        var remaining = spans.enumerated().filter { !source.contains($0.offset) }.map(\.element)
        let insertionIndex = min(destination - source.count(in: 0..<destination), remaining.count)
        remaining.insert(contentsOf: moving, at: max(insertionIndex, 0))
        spans = remaining
    }

    // Cached so the timeline is resolved once per change, not on every read.
    // Assigning only when the value differs keeps views that read just the
    // summary from redrawing on edits that leave the totals the same.
    private func recalculate() {
        let resolved = TimelineResolver.resolve(spans)
        if resolved != resolvedSpans { resolvedSpans = resolved }

        let newSummary = TimesheetSummary(resolved: resolved)
        if newSummary != summary { summary = newSummary }
    }
}
