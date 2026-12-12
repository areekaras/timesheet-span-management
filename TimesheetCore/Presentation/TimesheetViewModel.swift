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
        let start = spans.last?.end ?? TimeOfDay(hour: 9, minute: 0)
        let end = start.flatMap(oneHourAfter)
        return TimeSpan(kind: .work, start: start, end: end)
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

    private func oneHourAfter(_ time: TimeOfDay) -> TimeOfDay? {
        let minute = (time.minutesSinceMidnight + TimeOfDay.minutesPerHour) % TimeOfDay.minutesPerDay
        return TimeOfDay(
            hour: minute / TimeOfDay.minutesPerHour,
            minute: minute % TimeOfDay.minutesPerHour
        )
    }
}
