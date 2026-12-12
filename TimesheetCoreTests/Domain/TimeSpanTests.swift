import Testing
import TimesheetCore

struct TimeSpanTests {
    @Test func suggestedEnd_isOneHourAfterStart() throws {
        let span = try makeSpan(start: "14:00", end: nil)

        #expect(span.suggestedEnd == TimeOfDay(hour: 15, minute: 0))
    }

    @Test func suggestedStart_isOneHourBeforeEnd() throws {
        let span = try makeSpan(start: nil, end: "10:00")

        #expect(span.suggestedStart == TimeOfDay(hour: 9, minute: 0))
    }

    @Test func suggestedTimes_withNoTimes_areNineToTen() throws {
        let span = try makeSpan(start: nil, end: nil)

        #expect(span.suggestedStart == TimeOfDay(hour: 9, minute: 0))
        #expect(span.suggestedEnd == TimeOfDay(hour: 10, minute: 0))
    }

    @Test func suggestedTimes_acrossMidnight_stayOneHourApart() throws {
        let lateStart = try makeSpan(start: "23:30", end: nil)
        let earlyEnd = try makeSpan(start: nil, end: "00:30")

        #expect(lateStart.suggestedEnd == TimeOfDay(hour: 0, minute: 30))
        #expect(earlyEnd.suggestedStart == TimeOfDay(hour: 23, minute: 30))
    }

    // MARK: - Helpers

    private func makeSpan(
        start: String?,
        end: String?,
        sourceLocation: SourceLocation = #_sourceLocation
    ) throws -> TimeSpan {
        TimeSpan(
            kind: .work,
            start: try start.map { try time($0, sourceLocation: sourceLocation) },
            end: try end.map { try time($0, sourceLocation: sourceLocation) }
        )
    }

    private func time(
        _ text: String,
        sourceLocation: SourceLocation
    ) throws -> TimeOfDay {
        try #require(
            TimeOfDay(text),
            "Invalid time in test: \(text)",
            sourceLocation: sourceLocation
        )
    }
}
