# Timesheet Span Management

iOS app to view and manage the work and break spans of a workday. Xcode project: `Atlas`.

## Requirements (BDD)

**Narrative.** As an employee, I want to record my work and break spans for a workday, including overnight shifts, so that my worked time is calculated correctly.

| Scenario | Given | When | Then |
|---|---|---|---|
| Simple work span | Work 09:00 to 17:00 | totals are calculated | worked time is 8 h |
| Single overnight span | Work 22:00 to 02:00 | totals are calculated | worked time is 4 h, ending on the next day |
| Consecutive overnight spans | Work 22:00 to 02:00, then Work 02:00 to 08:00 | totals are calculated | the second span is on the next day, worked time is 10 h (see note below) |
| Lunch excluded | Work 09:00 to 12:00, Lunch 12:00 to 12:30, Work 12:30 to 17:00 | totals are calculated | worked time is 7.5 h |
| Paid break excluded | a Paid Break 15:00 to 15:15 | totals are calculated | the break is not counted as worked time |
| Multiple independent breaks | two lunch spans | one is edited or disabled | the other is unchanged |
| Disable one lunch | two lunch spans | the first is disabled | it is kept, excluded from totals, the second is unchanged |
| Invalid or missing time | a span with a missing or invalid time | totals are calculated | the span is flagged, excluded, and the total shows a warning |
| State consistency | any span | it is edited, disabled, removed or reordered | totals and dates update immediately |

**Note on the consecutive overnight scenario.** The brief expects 12 h for Work 22:00 to 02:00 followed by Work 02:00 to 08:00. By the given times this is 4 h + 6 h = 10 h, so the app and its tests use 10 h. The day assignment (both 02:00 times on the next day) matches the brief.

## Date and time rules

| Question | Rule |
|---|---|
| Does an end time belong to the same or the next day? | If the end is earlier than the start, the span ends on the next day. 22:00 to 02:00 is 4 h. This also applies to lunch and paid breaks. |
| How are sequential spans assigned to dates? | Spans are read in list order, which is the chronological order. Each span starts at the first occurrence of its start time **at or after** the end of the previous valid span. If its start time is earlier than that end, it is on the next day. |
| Equal boundaries (A ends 02:00, B starts 02:00)? | Contiguous, no rollover. |
| Equal start and end (09:00 to 09:00)? | Invalid. It could mean 0 h or 24 h, so the app does not guess. The span is flagged and excluded. |
| Missing or invalid values? | The span is kept and flagged with the reason. It is excluded from totals, does not move the timeline, and the total shows how many spans it excludes. |
| Disabled spans? | Kept and shown (dimmed). Excluded from the calculation only. They still hold their place on the timeline, so disabling a span never changes the dates of the others. |
| Time zones and DST | Durations use wall-clock minutes for the selected workday. DST shifts are not applied. |
