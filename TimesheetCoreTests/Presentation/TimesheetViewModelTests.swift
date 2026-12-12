import Foundation
import Testing
import TimesheetCore

@MainActor
struct TimesheetViewModelTests {
    @Test func initialSpans_areResolvedAndTotalled() throws {
        let sut = makeSUT(spans: [
            try span(.work, "09:00", "12:00"),
            try span(.lunch, "12:00", "12:30"),
        ])

        #expect(sut.resolvedSpans.count == 2)
        #expect(sut.summary.workedMinutes == 3 * 60)
        #expect(sut.summary.breakMinutes == 30)
    }

    @Test func editingSpan_updatesTotal() throws {
        var work = try span(.work, "09:00", "17:00")
        let sut = makeSUT(spans: [work])

        work.end = TimeOfDay(hour: 18, minute: 0)
        sut.update(work)

        #expect(sut.summary.workedMinutes == 9 * 60)
    }

    @Test func addingSameSpanTwice_keepsOneCopy() throws {
        let work = try span(.work, "20:00", "21:00")
        let sut = makeSUT(spans: [])

        sut.add(work)
        sut.add(work)

        #expect(sut.spans.count == 1)
    }

    @Test func disablingOneLunch_leavesOtherLunchUnchanged() throws {
        let first = try span(.lunch, "12:00", "12:30")
        let second = try span(.lunch, "12:30", "13:00")
        let sut = makeSUT(spans: [try span(.work, "09:00", "12:00"), first, second])

        sut.setEnabled(false, forSpanWithID: first.id)

        #expect(sut.spans[1].isEnabled == false)
        #expect(sut.spans[2] == second)
        #expect(sut.summary.breakMinutes == 30)
    }

    @Test func removingSpan_updatesTotal() throws {
        let morning = try span(.work, "09:00", "12:00")
        let afternoon = try span(.work, "13:00", "17:00")
        let sut = makeSUT(spans: [morning, afternoon])

        sut.removeSpans(atOffsets: [1])

        #expect(sut.spans.map(\.id) == [morning.id])
        #expect(sut.summary.workedMinutes == 3 * 60)
    }

    @Test func movingSpan_changesTimelineOrderAndDays() throws {
        let morning = try span(.work, "09:00", "12:00")
        let afternoon = try span(.work, "13:00", "17:00")
        let sut = makeSUT(spans: [afternoon, morning])
        #expect(try sut.resolvedSpans[1].placement.get().startDayOffset == 1)

        sut.moveSpans(fromOffsets: [1], toOffset: 0)

        #expect(sut.spans.map(\.id) == [morning.id, afternoon.id])
        #expect(try sut.resolvedSpans[0].placement.get().startDayOffset == 0)
        #expect(try sut.resolvedSpans[1].placement.get().startDayOffset == 0)
    }

    @Test func nextSpan_whenListIsEmpty_startsAtNineForOneHour() {
        let sut = makeSUT(spans: [])

        let next = sut.makeNextSpan()

        #expect(next.start == TimeOfDay(hour: 9, minute: 0))
        #expect(next.end == TimeOfDay(hour: 10, minute: 0))
    }

    @Test func nextSpan_startsWhereLastSpanEnds() throws {
        let sut = makeSUT(spans: [try span(.work, "22:00", "23:30")])

        let next = sut.makeNextSpan()

        #expect(next.start == TimeOfDay(hour: 23, minute: 30))
        #expect(next.end == TimeOfDay(hour: 0, minute: 30))
    }

    @Test func preview_ofNewSpanAfterLateSpan_startsOnNextDay() throws {
        let sut = makeSUT(spans: [try span(.work, "22:00", "23:00")])

        let preview = sut.preview(try span(.work, "09:00", "10:00"))

        #expect(try preview.placement.get().startDayOffset == 1)
    }

    @Test func preview_ofEditedSpan_usesItsPlaceInTheList() throws {
        var morning = try span(.work, "09:00", "12:00")
        let sut = makeSUT(spans: [morning, try span(.work, "13:00", "17:00")])

        morning.start = TimeOfDay(hour: 8, minute: 0)
        let preview = sut.preview(morning)

        #expect(try preview.placement.get().startDayOffset == 0)
        #expect(try preview.placement.get().durationMinutes == 4 * 60)
    }

    @Test func preview_ofEqualTimes_reportsTheSameIssueAsTheList() throws {
        let sut = makeSUT(spans: [])

        let preview = sut.preview(try span(.work, "09:00", "09:00"))

        #expect(preview.placement == .failure(.equalStartAndEnd))
    }

    @Test func preview_doesNotChangeTheList() throws {
        let work = try span(.work, "09:00", "17:00")
        let sut = makeSUT(spans: [work])

        _ = sut.preview(try span(.work, "18:00", "19:00"))

        #expect(sut.spans == [work])
        #expect(sut.summary.workedMinutes == 8 * 60)
    }

    @Test func spansMoved_whenEditPushesLaterSpanToNextDay_isOne() throws {
        var morning = try span(.work, "09:00", "12:00")
        let sut = makeSUT(spans: [morning, try span(.work, "13:00", "17:00")])

        morning.end = TimeOfDay(hour: 14, minute: 0)

        #expect(sut.spansMovedToAnotherDay(by: morning) == 1)
    }

    @Test func spansMoved_whenEditKeepsDays_isZero() throws {
        var morning = try span(.work, "09:00", "12:00")
        let sut = makeSUT(spans: [morning, try span(.work, "13:00", "17:00")])

        morning.end = TimeOfDay(hour: 12, minute: 30)

        #expect(sut.spansMovedToAnotherDay(by: morning) == 0)
    }

    @Test func spansMoved_whenEditBringsLaterSpanBack_isOne() throws {
        var morning = try span(.work, "09:00", "14:00")
        let sut = makeSUT(spans: [morning, try span(.work, "13:00", "17:00")])

        morning.end = TimeOfDay(hour: 12, minute: 0)

        #expect(sut.spansMovedToAnotherDay(by: morning) == 1)
    }

    @Test func spansMoved_forNewSpan_isZero() throws {
        let sut = makeSUT(spans: [try span(.work, "22:00", "23:00")])

        #expect(sut.spansMovedToAnotherDay(by: try span(.work, "09:00", "10:00")) == 0)
    }

    @Test func workday_startsAtMidnightInTheWorkTimeZone() throws {
        let newYork = try #require(TimeZone(identifier: "America/New_York"))
        let lateEveningInNewYork = try Date("2026-12-12T03:00:00Z", strategy: .iso8601)
        let sut = TimesheetViewModel(
            workdayDate: lateEveningInNewYork,
            settings: TimesheetSettings(workTimeZone: newYork, hourCounting: .elapsed)
        )

        let midnightInNewYork = try Date("2026-12-11T05:00:00Z", strategy: .iso8601)
        #expect(sut.workday.startOfDay == midnightInNewYork)
    }

    // MARK: - Helpers

    private func makeSUT(spans: [TimeSpan]) -> TimesheetViewModel {
        TimesheetViewModel(
            workdayDate: Date(timeIntervalSince1970: 0),
            spans: spans,
            settings: TimesheetSettings(workTimeZone: .gmt, hourCounting: .elapsed)
        )
    }

    private func span(
        _ kind: SpanKind,
        _ start: String,
        _ end: String,
        sourceLocation: SourceLocation = #_sourceLocation
    ) throws -> TimeSpan {
        let startTime = try #require(
            TimeOfDay(start),
            "Invalid start time in test: \(start)",
            sourceLocation: sourceLocation
        )
        let endTime = try #require(
            TimeOfDay(end),
            "Invalid end time in test: \(end)",
            sourceLocation: sourceLocation
        )
        return TimeSpan(kind: kind, start: startTime, end: endTime)
    }
}
