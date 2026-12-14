import Foundation
import Testing
import TimesheetCore

// New York, 2026: clocks go forward on the night of 7 to 8 March and back
// on the night of 31 October to 1 November.
@MainActor
struct DaylightSavingTests {
    @Test(arguments: [
        ("2026-03-07", TimesheetSettings.HourCounting.elapsed, 7 * 60),
        ("2026-10-31", .elapsed, 9 * 60),
        ("2026-11-14", .elapsed, 8 * 60),
        ("2026-03-07", .byTheClock, 8 * 60),
        ("2026-10-31", .byTheClock, 8 * 60),
    ])
    func overnightShift_countsHoursByTheCompanyRule(
        night: String,
        hourCounting: TimesheetSettings.HourCounting,
        expectedMinutes: Int
    ) throws {
        let settings = TimesheetSettings(workTimeZone: try newYork(), hourCounting: hourCounting)
        let shift = TimeSpan(kind: .work, start: try time("22:00"), end: try time("06:00"))

        let sut = TimesheetViewModel(
            workdayDate: try noon(on: night, settings: settings),
            spans: [shift],
            settings: settings
        )

        #expect(sut.summary.workedMinutes == expectedMinutes)
    }

    @Test func changingWorkdayToClockChangeNight_updatesTheTotal() throws {
        let settings = TimesheetSettings(workTimeZone: try newYork(), hourCounting: .elapsed)
        let shift = TimeSpan(kind: .work, start: try time("22:00"), end: try time("06:00"))
        let sut = TimesheetViewModel(
            workdayDate: try noon(on: "2026-11-14", settings: settings),
            spans: [shift],
            settings: settings
        )

        sut.workdayDate = try noon(on: "2026-10-31", settings: settings)

        #expect(sut.summary.workedMinutes == 9 * 60)
    }

    @Test(arguments: [
        ("2026-10-31", "22:00", "06:00", 60),
        ("2026-03-07", "22:00", "06:00", -60),
        ("2026-11-14", "22:00", "06:00", 0),
        ("2026-10-31", "18:00", "22:00", 0),
    ])
    func clockChange_isElapsedMinusClockTime(
        night: String,
        start: String,
        end: String,
        expectedMinutes: Int
    ) throws {
        let settings = TimesheetSettings(workTimeZone: try newYork(), hourCounting: .elapsed)
        let workday = Workday(date: try noon(on: night, settings: settings), calendar: settings.calendar)
        let span = TimeSpan(kind: .work, start: try time(start), end: try time(end))
        let resolved = try #require(TimelineResolver.resolve([span]).first)

        let placement = try resolved.placement.get()

        #expect(workday.clockChangeMinutes(of: placement) == expectedMinutes)
    }

    @Test func skippedTime_isReadAsIfTheClockHadNotJumped() throws {
        let workday = try newYorkWorkday(on: "2026-03-07")
        let twoThirtyNextNight = TimeOfDay.minutesPerDay + 150

        let threeThirtyDaylightTime = try Date("2026-03-08T07:30:00Z", strategy: .iso8601)

        let date = try #require(workday.date(atMinute: twoThirtyNextNight))

        #expect(date == threeThirtyDaylightTime)
    }

    @Test func repeatedTime_isTheFirstOccurrence() throws {
        let workday = try newYorkWorkday(on: "2026-10-31")
        let oneThirtyNextNight = TimeOfDay.minutesPerDay + 90

        let firstOneThirty = try Date("2026-11-01T05:30:00Z", strategy: .iso8601)

        let date = try #require(workday.date(atMinute: oneThirtyNextNight))

        #expect(date == firstOneThirty)
    }

    @Test(arguments: [
        ("2026-03-07", "22:00", "02:30", [ClockChangeTime.Kind.skipped], [ClockChangeTime.Boundary.end]),
        ("2026-03-08", "02:15", "02:45", [.skipped, .skipped], [.start, .end]),
        ("2026-03-07", "22:00", "06:00", [], []),
        ("2026-10-31", "22:00", "01:30", [.repeated], [.end]),
        ("2026-11-01", "01:30", "02:30", [.repeated], [.start]),
        ("2026-10-31", "22:00", "06:00", [], []),
    ])
    func clockChangeTimes_areTheBoundariesSkippedOrRepeated(
        night: String,
        start: String,
        end: String,
        expectedKinds: [ClockChangeTime.Kind],
        expectedBoundaries: [ClockChangeTime.Boundary]
    ) throws {
        let workday = try newYorkWorkday(on: night)
        let span = TimeSpan(kind: .work, start: try time(start), end: try time(end))
        let resolved = try #require(TimelineResolver.resolve([span]).first)
        let placement = try resolved.placement.get()

        let times = workday.clockChangeTimes(of: placement)

        #expect(times.map(\.kind) == expectedKinds)
        #expect(times.map(\.boundary) == expectedBoundaries)
    }

    // MARK: - Helpers

    private func newYorkWorkday(on day: String) throws -> Workday {
        let settings = TimesheetSettings(workTimeZone: try newYork(), hourCounting: .elapsed)
        return Workday(date: try noon(on: day, settings: settings), calendar: settings.calendar)
    }

    private func newYork() throws -> TimeZone {
        try #require(TimeZone(identifier: "America/New_York"))
    }

    private func noon(on day: String, settings: TimesheetSettings) throws -> Date {
        let parts = day.split(separator: "-").compactMap { Int($0) }
        try #require(parts.count == 3, "Invalid date in test: \(day)")
        let components = DateComponents(year: parts[0], month: parts[1], day: parts[2], hour: 12)
        return try #require(settings.calendar.date(from: components))
    }

    private func time(_ text: String) throws -> TimeOfDay {
        try #require(TimeOfDay(text), "Invalid time in test: \(text)")
    }
}
