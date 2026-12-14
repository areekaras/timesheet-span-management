# Timesheet Span Management

iOS app to view and manage the work and break spans of a workday, including overnight shifts. Xcode project: `Atlas`.

## Contents
- [How to run](#how-to-run)
- [Supported behaviour](#supported-behaviour)
- [Requirements (BDD)](#requirements-bdd)
- [Date and time rules (assumptions)](#date-and-time-rules-assumptions)
- [Architecture](#architecture)
- [Key decisions and trade-offs](#key-decisions-and-trade-offs)
- [Testing](#testing)
- [Known limitations](#known-limitations)
- [Next steps](#next-steps)
- [Process](#process)
- [AI-use disclosure](#ai-use-disclosure)

## How to run
- Built and tested with Xcode 27.2. Minimum iOS 17.0. No third-party dependencies.
- Open `Atlas.xcodeproj`, select the **Atlas** scheme and an iPhone simulator.
- Run: **⌘R**. Debug builds start with a sample overnight shift so every rule is visible straight away.
- Test: **⌘U** runs all tests.

## Supported behaviour
- List spans in order with type, start and end time, calendar day of each end, and duration. Overnight days are highlighted.
- Add and edit spans (type, start, end, enabled). Start or end can be cleared to represent a missing value.
- Multiple lunch and paid-break spans, each edited or disabled independently.
- Disable or enable any span with a swipe, without deleting it. Delete with a swipe, reorder in edit mode.
- Total worked time from enabled Work spans, total break time, and a warning when invalid spans are excluded.
- Change the workday date. All dates update.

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
| Unusually long span | Lunch 12:00 to 11:30 | totals are calculated | it counts as 23.5 h and is flagged with a warning |
| Clocks go back | a New York timesheet counting elapsed time, Work 22:00 to 06:00 on 31 Oct 2026 | totals are calculated | worked time is 9 h, and the span says the clocks went back 1 h |
| Counted by the clock | the same shift, counting by the clock | totals are calculated | worked time is 8 h, and the span says the company counts the times shown |
| Employee travelling | the phone is set to another zone than the work time zone | the timesheet or the editor is open | both zones are named, and times stay in the work time zone |

**Note on the consecutive overnight scenario.** The brief expects 12 h for Work 22:00 to 02:00 followed by Work 02:00 to 08:00. By the given times this is 4 h + 6 h = 10 h, so the app and its tests use 10 h. The day assignment (both 02:00 times on the next day) matches the brief.

## Date and time rules (assumptions)

General assumptions:
- One timesheet covers one workday at a time.
- List order is the chronological order of the spans.
- A single span is shorter than 24 hours.
- Times are clock times in the **work time zone**: where the employee works, set by the employer, not read from the phone. Until settings come from the employer, the app uses the phone's zone.

| Question | Rule |
|---|---|
| Does an end time belong to the same or the next day? | If the end is earlier than the start, the span ends on the next day. 22:00 to 02:00 is 4 h. This also applies to lunch and paid breaks. |
| How are sequential spans assigned to dates? | Spans are read in list order, which is the chronological order. Each span starts at the first occurrence of its start time **at or after** the end of the previous valid span. If its start time is earlier than that end, it is on the next day. |
| Equal boundaries (A ends 02:00, B starts 02:00)? | Contiguous, no rollover. |
| Equal start and end (09:00 to 09:00)? | Invalid. It could mean 0 h or 24 h, so the app does not guess. The span is flagged and excluded. |
| Missing or invalid values? | The span is kept and flagged with the reason. It is excluded from totals, does not move the timeline, and the total shows how many spans it excludes. |
| Disabled spans? | Kept and shown (dimmed). Excluded from the calculation only. They still hold their place on the timeline, so disabling a span never changes the dates of the others. |
| Which time zone? | The work time zone in `TimesheetSettings`. Times are shown and picked in it on every phone. When the phone is set to another zone (for example while travelling), the timesheet and the editor name both zones. |
| Clocks going back or forward (DST)? | The employer chooses how hours are counted. **Elapsed** (default in the app): the real time worked, so a 22:00 to 06:00 shift is 9 h when the clocks go back and 7 h when they go forward, as US rules require. **By the clock**: the clock difference, always 8 h, the Australian default. Either way, a span that crosses the change says so. |
| A time skipped when the clocks go forward (02:30)? | Read as if the clock had not jumped (03:30), with a hint saying so. |
| A time that happens twice when the clocks go back (01:30)? | The first one is counted, with a hint saying so and that a manager can correct it. |
| Unusually long spans? | A lunch or paid break over 2 h, or a work span over 16 h, is kept and counted, with a warning. These lengths are possible but more likely a typo. |
| Default times in the editor? | A new span starts where the last one ends, or at 09:00 in an empty list, and lasts one hour. Turning a time back on puts it one hour from the other time (start one hour before the end, end one hour after the start). With neither time set, 09:00 to 10:00. |

## Architecture

Lightweight MVVM with the business rules in their own framework.

```mermaid
flowchart LR
    subgraph App["Atlas app target (SwiftUI)"]
        Views["TimesheetView, SpanRow, SpanEditorView"]
    end
    subgraph Core["TimesheetCore framework (no SwiftUI)"]
        VM["TimesheetViewModel<br/>@MainActor @Observable"]
        Resolver["TimelineResolver"]
        Summary["TimesheetSummary"]
        Workday["Workday"]
        Models["TimeSpan, TimeOfDay, SpanKind, SpanWarning"]
        Settings["TimesheetSettings"]
    end
    Views --> VM
    VM --> Resolver
    VM --> Summary
    VM --> Workday
    VM --> Settings
    Resolver --> Models
    Summary --> Models
```

| Layer | Responsibility |
|---|---|
| `TimeOfDay`, `TimeSpan`, `SpanKind` | Validated values. A time is minutes since midnight, never a formatted string. |
| `TimelineResolver` | Places spans on one continuous timeline and assigns days. Returns a placement or a `SpanIssue` per span. A placed span can carry a `SpanWarning`. |
| `TimesheetSettings` | The work time zone and how hours are counted (elapsed or by the clock). Required, never defaulted. |
| `TimesheetSummary` | Worked and break totals, using the counting rule, and the count of excluded invalid spans. |
| `Workday` | Converts timeline minutes to real dates in the work time zone, measures elapsed time, and finds clock changes, skipped and repeated times. |
| `TimesheetViewModel` | Holds the span list, the single source of truth. The resolved timeline and totals are recalculated whenever the list changes. Previews a draft in its place in the list, so the editor shows the same result the list will, including how many later spans the edit moves to another day. |
| SwiftUI views | Display and input only, in the work time zone. Formatting lives in `TimesheetFormat`. Grouped by screen (`Timesheet/`, `Editor/`) with shared `Labels/`. |

### How a span gets its day

Every time is placed on one line of minutes counted from 00:00 of the workday (day 0 is 0 to 1439, day 1 is 1440 to 2879).

```mermaid
flowchart TD
    A[Next span in list order] --> B{Start and end present?}
    B -- No --> X[Flag missingTime, skip, timeline unchanged]
    B -- Yes --> C{Start equals end?}
    C -- Yes --> Y[Flag equalStartAndEnd, skip, timeline unchanged]
    C -- No --> D[Start = start time on the day of the timeline end]
    D --> E{Start earlier than timeline end?}
    E -- Yes --> F[Move start to the next day]
    E -- No --> G[Keep start]
    F --> H[Length = end minus start, plus 24 h if end is earlier]
    G --> H
    H --> I[Timeline end = start + length]
    I --> A
```

Example: Work 22:00 to 02:00 is placed at minutes 1320 to 1560 (day 0 to day 1). Work 02:00 to 08:00 then starts at 1560 (day 1), not earlier, so it is 1560 to 1920. Total 240 + 360 minutes = 10 h.

## Key decisions and trade-offs

| Decision | Why | Trade-off |
|---|---|---|
| List order defines chronology | Matches how a timesheet is filled in and the brief's sequential scenarios. Makes day assignment deterministic. | A span entered out of order (a break at 15:00 after work until 17:00) is read as the next day. The UI shows the date in orange and explains the rule, and the editor shows the date before saving, plus how many later spans an edit moves to another day. |
| Equal start and end is invalid | 0 h and 24 h are both plausible. Guessing would produce a misleading total. | A true 24 h span is not supported. |
| Invalid spans are kept, flagged and excluded | No crash and no silently wrong total. The user sees which span and why. | The total is partial until fixed, so the UI says so. |
| Disabled spans keep their timeline place | Disabling one span must not move the dates of others. | A disabled span still affects the day of the spans after it. |
| Domain in a separate framework | Rules are tested without launching the UI and cannot depend on views. | One extra target. |
| Totals derived from the span list | One source of truth, so state cannot drift after edits. | Cached and recalculated on every change to the list, so the timeline is resolved once per edit rather than on every read. |
| Long spans warn instead of being rejected | A 2.5 h lunch can be real, so the total stays correct and the user is asked to check. | A typo still counts until the user fixes it. |
| Day placement in clock minutes, durations from real dates | Day rules stay simple integer arithmetic; only the length uses real dates, so clock changes are counted correctly. | Two representations of time to keep in step, covered by the DST tests. |
| Hour counting is an employer setting | DST pay rules differ by country and agreement (US: hours actually worked; Australia: by the clock by default). | No settings screen yet: the composition root passes the setting. |
| Work time zone, not phone or company zone | A remote employee works by their own clock, and a travelling phone must not change past entries. | One zone per timesheet. |

## Testing

Run with **⌘U** (Atlas scheme). The core tests have no host application, so they run without launching the app. Tests pass fixed settings (GMT or New York), so results do not depend on the Mac's time zone.

**Clock-change demo:** run the **Atlas (DST demo)** scheme (launch argument `-dstDemo`, debug builds only). It opens a New York timesheet on the night the clocks go back. Previews named "(New York)" show both nights, both counting rules and the editor hints on any Mac.

| Suite | Covers |
|---|---|
| `TimeOfDayTests` | Valid parsing, malformed input (`24:00`, `12:60`, `+9:00`, `9:5`, letters, extra parts, full-width digits), out-of-range values, adding minutes across midnight |
| `TimeSpanTests` | Suggested start and end when a time is turned back on, including across midnight and with no times set |
| `SpanWarningTests` | Each limit on both sides (exactly at the limit, one minute over), the typo cases, no warning on invalid spans |
| `TimelineResolverTests` | Every brief scenario, plus equal boundaries, start earlier than previous end, overnight lunch, span ending at midnight, invalid span in the middle, disabled span not shifting later dates |
| `WorkdayTests` | Timeline minutes past midnight map to the next calendar day |
| `DaylightSavingTests` | New York 2026: 22:00 to 06:00 counts 7 h, 9 h or 8 h by night and rule; changing the workday date recalculates; the clock-change amount per span; skipped time read as 03:30; repeated time is the first; which starts and ends are skipped or repeated |
| `TimesheetViewModelTests` | Edit updates totals, adding the same span twice keeps one copy, disabling one lunch leaves the other unchanged, remove deletes the row shown, reorder changes the day assignment, next span starts where the last ended or at 09:00, the workday starts at midnight in the work time zone, previewing a draft (next-day placement, editing in place, same issue as the list, list unchanged), counting later spans an edit moves (pushed forward, brought back, unchanged, new span) |

The follow-up change requests in section 8 of the brief are already covered by `consecutiveOvernightSpans`, `lunchEndingBeforeItStarts_isOvernightLunch`, `equalBoundary_isContiguousWithoutRollover` and `startEarlierThanPreviousEnd_rollsToNextDay`.

## Known limitations
- Data is in memory only. Not persisted between launches (not required by the brief).
- Out-of-order entries roll to the next day rather than being detected as overlaps.
- One work time zone per timesheet. Work done in another zone must be typed in work-zone times, or the zone changed.
- In the repeated hour when the clocks go back, the second occurrence (for example the second 01:30) cannot be chosen. The first is counted and the span says so.
- In the few zones that change the clock at midnight, the day of the change starts at 01:00, so a span typed on that day may be read an hour off.
- Settings are passed in code. There is no settings screen and they do not come from the employer yet.
- A span cannot be 24 h or longer.
- No UI tests yet. Behaviour was checked manually in the simulator against every scenario.

## Next steps
1. Let the user pick the day for a span.
2. Let the user choose which occurrence of a repeated time they mean, only when it is ambiguous.
3. Settings from the employer (work time zone per employee or site, hour counting per agreement), and a manager view converted to the manager's zone.
4. Persistence behind a repository protocol, with an in-memory implementation for previews and tests (replacing the debug-only sample data).
5. One UI test for the main flow, and snapshot tests for row states.
6. A small design system (spacing and type tokens, row and badge components).
7. Translations through the existing String Catalog.
8. CI running the tests on every pull request.

## Process
- Requirements were written as BDD scenarios and date rules first, then implemented test-first. Every commit builds with tests passing.
- The project scaffold and repo conventions (gitignore, PR template) were prepared before the timed window (PR #1). All assignment work is in the later pull requests.
- Short-lived branches (`type/short-description`), one purpose each, merged through pull requests with merge commits so the history shows each step.
- Commits follow [Conventional Commits](https://www.conventionalcommits.org).

## AI-use disclosure

**Tool:** Claude (Anthropic), as a pair programmer. No other external code or libraries.

**Approach (spec first)**
- BDD scenarios and date rules written and agreed first, then tests, then code.

**My decisions**
- The rules for ambiguous cases: sequential day assignment, equal times invalid, disabled spans keep their place, invalid spans flagged instead of guessed.
- The module boundary (domain framework without UI) and the scope cut (no design system, no persistence).

**What AI helped with**
- Drafting domain code, tests, SwiftUI views and this README from the specs.
- Explaining compiler errors during setup.

**What I did myself**
- Project and repository setup, branches, pull requests and commit structure.
- Reviewed every change, ran tests and the app at each step.
- Directed review changes: no magic numbers, readable guards and declarations, no global helpers, view bodies split into named parts, previews, sample data limited to debug builds.
- Checked every brief scenario by hand in the simulator.
- Checked the brief's 12 h figure after the failing test (10 h by the given times).
