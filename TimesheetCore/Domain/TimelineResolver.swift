/// Places spans on the workday timeline in list order.
///
/// Rules (see README, "Date and time rules"):
/// - A span starts at the first occurrence of its start time at or after the previous valid span's end.
///   Equal boundaries are contiguous and do not roll over.
/// - An end time earlier than the start time ends on the following day.
/// - Equal start and end times are ambiguous (0 h or 24 h) and are rejected.
/// - Invalid spans are not placed and do not move the timeline forward.
/// - Disabled spans are still placed, so disabling a span never shifts the dates of other spans.
public enum TimelineResolver {
    public static func resolve(_ spans: [TimeSpan]) -> [ResolvedSpan] {
        var timelineEnd = 0
        return spans.map { span in
            let placement = place(span, notBefore: timelineEnd)
            if case .success(let placed) = placement {
                timelineEnd = placed.endMinute
            }
            return ResolvedSpan(span: span, placement: placement)
        }
    }

    private static func place(
        _ span: TimeSpan,
        notBefore timelineEnd: Int
    ) -> Result<Placement, SpanIssue> {
        guard let start = span.start, let end = span.end else { return .failure(.missingTime) }
        guard start != end else { return .failure(.equalStartAndEnd) }

        let minutesPerDay = TimeOfDay.minutesPerDay
        let timelineEndDay = timelineEnd / minutesPerDay

        var startMinute = timelineEndDay * minutesPerDay + start.minutesSinceMidnight
        if startMinute < timelineEnd {
            startMinute += minutesPerDay
        }

        let clockDifference = end.minutesSinceMidnight - start.minutesSinceMidnight
        let length = (clockDifference + minutesPerDay) % minutesPerDay

        return .success(Placement(startMinute: startMinute, endMinute: startMinute + length))
    }
}
