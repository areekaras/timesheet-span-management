import Testing
import TimesheetCore

struct SpanWarningTests {
    @Test(arguments: [
        (.lunch, "12:00", "14:00", nil),
        (.lunch, "12:00", "14:01", .longBreak),
        (.lunch, "12:00", "11:30", .longBreak),
        (.paidBreak, "15:00", "17:01", .longBreak),
        (.work, "06:00", "22:00", nil),
        (.work, "06:00", "22:01", .longWork),
        (.work, "09:00", "08:00", .longWork),
    ] as [(SpanKind, String, String, SpanWarning?)])
    func warning_dependsOnKindAndLength(
        kind: SpanKind,
        start: String,
        end: String,
        expected: SpanWarning?
    ) throws {
        let startTime = try #require(TimeOfDay(start))
        let endTime = try #require(TimeOfDay(end))
        let span = TimeSpan(kind: kind, start: startTime, end: endTime)

        let resolved = try #require(TimelineResolver.resolve([span]).first)

        #expect(resolved.warning == expected)
    }

    @Test func invalidSpan_hasNoWarning() throws {
        let startTime = try #require(TimeOfDay("12:00"))
        let span = TimeSpan(kind: .lunch, start: startTime, end: nil)

        let resolved = try #require(TimelineResolver.resolve([span]).first)

        #expect(resolved.warning == nil)
    }
}
