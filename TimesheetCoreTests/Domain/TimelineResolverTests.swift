import Testing
import TimesheetCore

struct TimelineResolverTests {

    // MARK: - Acceptance scenarios

    @Test func simpleWorkSpan_countsEightHours() throws {
        let summary = try summary(of: [span(.work, "09:00", "17:00")])

        #expect(summary.workedMinutes == 8 * 60)
    }

    @Test func overnightSpan_countsFourHoursAndEndsNextDay() throws {
        let overnight = try span(.work, "22:00", "02:00")
        let placement = try placement(of: overnight)

        #expect(placement.durationMinutes == 4 * 60)
        #expect(placement.startDayOffset == 0)
        #expect(placement.endDayOffset == 1)
        #expect(summary(of: [overnight]).workedMinutes == 4 * 60)
    }

    // The brief states 12 h for this scenario, but 22:00-02:00 (4 h) + 02:00-08:00 (6 h) is 10 h.
    // See README, "Note on the consecutive overnight scenario".
    @Test func consecutiveOvernightSpans_areSequentialAndTotalTenHours() throws {
        let spans = [try span(.work, "22:00", "02:00"), try span(.work, "02:00", "08:00")]
        let resolved = TimelineResolver.resolve(spans)
        let second = try resolved[1].placement.get()

        #expect(second.startDayOffset == 1)
        #expect(second.endDayOffset == 1)
        #expect(TimesheetSummary(resolved: resolved, minutes: \.durationMinutes).workedMinutes == 10 * 60)
    }

    @Test func lunchIsExcludedFromWorkedTime() throws {
        let summary = try summary(of: [
            span(.work, "09:00", "12:00"),
            span(.lunch, "12:00", "12:30"),
            span(.work, "12:30", "17:00"),
        ])

        #expect(summary.workedMinutes == 450)
        #expect(summary.breakMinutes == 30)
    }

    @Test func paidBreakIsExcludedFromWorkedTime() throws {
        let summary = try summary(of: [
            span(.work, "09:00", "15:00"),
            span(.paidBreak, "15:00", "15:15"),
            span(.work, "15:15", "17:00"),
        ])

        #expect(summary.workedMinutes == 7 * 60 + 45)
        #expect(summary.breakMinutes == 15)
    }

    @Test func disablingFirstLunch_excludesOnlyThatLunch() throws {
        let summary = try summary(of: [
            span(.work, "09:00", "12:00"),
            span(.lunch, "12:00", "12:30", isEnabled: false),
            span(.lunch, "12:30", "13:00"),
            span(.work, "13:00", "17:00"),
        ])

        #expect(summary.breakMinutes == 30)
        #expect(summary.workedMinutes == 7 * 60)
    }

    @Test func missingTime_isFlaggedAndExcludedFromTotal() throws {
        let resolved = TimelineResolver.resolve([
            try span(.work, "09:00", "12:00"),
            try span(.work, nil, "17:00"),
            try span(.work, "13:00", nil),
        ])
        let summary = TimesheetSummary(resolved: resolved, minutes: \.durationMinutes)

        #expect(resolved[1].placement == .failure(.missingTime))
        #expect(resolved[2].placement == .failure(.missingTime))
        #expect(summary.workedMinutes == 3 * 60)
        #expect(summary.invalidSpanCount == 2)
        #expect(!summary.isComplete)
    }

    // MARK: - Date rules

    @Test func equalStartAndEnd_isRejectedAsAmbiguous() throws {
        let resolved = TimelineResolver.resolve([try span(.work, "09:00", "09:00")])

        #expect(resolved[0].placement == .failure(.equalStartAndEnd))
        #expect(TimesheetSummary(resolved: resolved, minutes: \.durationMinutes).workedMinutes == 0)
    }

    @Test func equalBoundary_isContiguousWithoutRollover() throws {
        let resolved = TimelineResolver.resolve([
            try span(.work, "09:00", "12:00"),
            try span(.work, "12:00", "13:00"),
        ])

        #expect(try resolved[1].placement.get().startMinute == 12 * 60)
    }

    @Test func startEarlierThanPreviousEnd_rollsToNextDay() throws {
        let resolved = TimelineResolver.resolve([
            try span(.work, "18:00", "23:00"),
            try span(.work, "01:00", "03:00"),
        ])
        let second = try resolved[1].placement.get()

        #expect(second.startDayOffset == 1)
        #expect(TimesheetSummary(resolved: resolved, minutes: \.durationMinutes).workedMinutes == 7 * 60)
    }

    @Test func lunchEndingBeforeItStarts_isOvernightLunch() throws {
        let placement = try placement(of: span(.lunch, "23:30", "00:15"))

        #expect(placement.durationMinutes == 45)
        #expect(placement.endDayOffset == 1)
    }

    @Test func spanEndingAtMidnight_endsOnNextDay() throws {
        let placement = try placement(of: span(.work, "22:00", "00:00"))

        #expect(placement.durationMinutes == 2 * 60)
        #expect(placement.endDayOffset == 1)
    }

    @Test func invalidSpan_doesNotMoveTheTimeline() throws {
        let resolved = TimelineResolver.resolve([
            try span(.work, "22:00", "02:00"),
            try span(.work, nil, nil),
            try span(.work, "02:00", "08:00"),
        ])

        #expect(try resolved[2].placement.get().startDayOffset == 1)
        #expect(TimesheetSummary(resolved: resolved, minutes: \.durationMinutes).workedMinutes == 10 * 60)
    }

    @Test func disabledSpan_keepsItsPlaceSoLaterDatesDoNotShift() throws {
        let enabled = TimelineResolver.resolve([
            try span(.work, "20:00", "23:00"),
            try span(.lunch, "23:00", "00:30"),
            try span(.work, "00:30", "04:00"),
        ])
        let disabled = TimelineResolver.resolve([
            try span(.work, "20:00", "23:00"),
            try span(.lunch, "23:00", "00:30", isEnabled: false),
            try span(.work, "00:30", "04:00"),
        ])

        #expect(enabled[2].placement == disabled[2].placement)
        #expect(TimesheetSummary(resolved: disabled, minutes: \.durationMinutes).workedMinutes == 3 * 60 + 210)
    }

    // MARK: - Helpers

    private func span(
        _ kind: SpanKind,
        _ start: String?,
        _ end: String?,
        isEnabled: Bool = true,
        sourceLocation: SourceLocation = #_sourceLocation
    ) throws -> TimeSpan {
        TimeSpan(
            kind: kind,
            start: try start.map { try time($0, sourceLocation: sourceLocation) },
            end: try end.map { try time($0, sourceLocation: sourceLocation) },
            isEnabled: isEnabled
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

    private func summary(of spans: [TimeSpan]) -> TimesheetSummary {
        TimesheetSummary(resolved: TimelineResolver.resolve(spans), minutes: \.durationMinutes)
    }

    private func placement(of span: TimeSpan) throws -> Placement {
        try TimelineResolver.resolve([span])[0].placement.get()
    }
}
