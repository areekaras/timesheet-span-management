import Foundation
import Testing
import TimesheetCore

struct WorkdayTests {
    @Test func dateAtMinute_pastMidnight_isOnFollowingCalendarDay() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "UTC"))
        let day = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 8)))
        let workday = Workday(date: day, calendar: calendar)

        let date = try #require(workday.date(atMinute: 26 * 60))

        let components = calendar.dateComponents([.day, .hour, .minute], from: date)
        #expect(components.day == 9)
        #expect(components.hour == 2)
        #expect(components.minute == 0)
    }
}
