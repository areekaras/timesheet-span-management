// Warnings never change the totals. They point at lengths that are
// possible but more likely a typo, such as a 12:00 to 11:30 lunch.
public enum SpanWarning: Equatable, Sendable {
    case longBreak
    case longWork

    public static let longBreakMinutes = 2 * TimeOfDay.minutesPerHour
    public static let longWorkMinutes = 16 * TimeOfDay.minutesPerHour
}
