import Foundation
import Observation

@MainActor
@Observable
public final class TimesheetViewModel {
    public var workdayDate: Date {
        didSet { recalculate() }
    }
    public private(set) var spans: [TimeSpan] {
        didSet { recalculate() }
    }
    public private(set) var resolvedSpans: [ResolvedSpan] = []
    public private(set) var summary = TimesheetSummary(resolved: [], minutes: \.durationMinutes)
    public let settings: TimesheetSettings
    private let calendar: Calendar

    public init(
        workdayDate: Date,
        spans: [TimeSpan] = [],
        settings: TimesheetSettings
    ) {
        self.workdayDate = workdayDate
        self.spans = spans
        self.settings = settings
        self.calendar = settings.calendar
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
        let (candidate, index) = list(saving: draft)
        return TimelineResolver.resolve(candidate)[index]
    }

    // Only spans after the draft can move, because placement runs in list order.
    // A new span is appended, so nothing comes after it.
    public func spansMovedToAnotherDay(by draft: TimeSpan) -> Int {
        let (candidate, index) = list(saving: draft)
        guard index < spans.endIndex else { return 0 }

        let later = (index + 1)...
        let before = resolvedSpans[later]
        let after = TimelineResolver.resolve(candidate)[later]
        return zip(before, after)
            .filter { startDay(of: $0) != startDay(of: $1) }
            .count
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

    private func list(saving draft: TimeSpan) -> (spans: [TimeSpan], index: Int) {
        var candidate = spans
        if let existing = candidate.firstIndex(where: { $0.id == draft.id }) {
            candidate[existing] = draft
            return (candidate, existing)
        }
        candidate.append(draft)
        return (candidate, candidate.endIndex - 1)
    }

    private func startDay(of item: ResolvedSpan) -> Int? {
        try? item.placement.get().startDayOffset
    }

    // Cached so the timeline is resolved once per change, not on every read.
    // Assigning only when the value differs keeps views that read just the
    // summary from redrawing on edits that leave the totals the same.
    private func recalculate() {
        let resolved = TimelineResolver.resolve(spans)
        if resolved != resolvedSpans { resolvedSpans = resolved }

        let workday = workday
        let newSummary = TimesheetSummary(resolved: resolved) { placement in
            settings.hourCounting.minutes(of: placement, on: workday)
        }
        if newSummary != summary { summary = newSummary }
    }
}
