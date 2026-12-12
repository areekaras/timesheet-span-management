import Testing
import TimesheetCore

struct TimeOfDayTests {
    @Test(arguments: [
        ("00:00", 0),
        ("09:00", 540),
        ("9:05", 545),
        (" 07:30 ", 450),
        ("23:59", 1439),
    ])
    func parse_validInput_returnsMinutesSinceMidnight(
        text: String,
        expected: Int
    ) throws {
        let time = try #require(TimeOfDay(text))
        #expect(time.minutesSinceMidnight == expected)
    }

    @Test(arguments: [
        "", "24:00", "12:60", "-1:00", "+9:00",
        "9", "9:5", "ab:cd", "12:00:00", "１２:００",
    ])
    func parse_malformedInput_returnsNil(text: String) {
        #expect(TimeOfDay(text) == nil)
    }

    @Test func init_outOfRangeComponents_returnsNil() {
        #expect(TimeOfDay(hour: 24, minute: 0) == nil)
        #expect(TimeOfDay(hour: 10, minute: -1) == nil)
    }

    @Test(arguments: [
        ("09:00", 60, "10:00"),
        ("23:30", 60, "00:30"),
        ("00:30", -60, "23:30"),
    ])
    func adding_wrapsAroundMidnight(
        start: String,
        minutes: Int,
        expected: String
    ) throws {
        let time = try #require(TimeOfDay(start))
        #expect(time.adding(minutes: minutes) == TimeOfDay(expected))
    }
}
