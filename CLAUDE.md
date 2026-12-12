# CLAUDE.md

Guidance for AI coding agents working in this repository. Read `README.md` first: it holds the requirements (BDD) and the date and time rules.

## Project
- iOS app "Timesheet Span Management". Xcode project `Atlas`, scheme `Atlas`, iOS 17.0+, Swift 6 language mode.
- `TimesheetCore/` framework: domain rules and the view model. No UI code.
- `Atlas/` app target: SwiftUI views and the composition root only.
- `TimesheetCoreTests/`: Swift Testing suites, run without a host app.

## Commands
- Build and test: `xcodebuild test -project Atlas.xcodeproj -scheme Atlas -destination 'platform=iOS Simulator,name=iPhone 18 Pro'`
- Every change must leave the build green and all tests passing.

## Architecture rules
- Never import SwiftUI in `TimesheetCore`. The app depends on the core, never the reverse.
- Times are `TimeOfDay` (minutes since midnight). Never calculate with formatted strings or `Date` in the rules; `Workday` converts minutes to dates for display only.
- `TimesheetViewModel.spans` is the single source of truth. Do not store values that can be derived from it unless they are recomputed whenever `spans` changes.
- Find spans by `id`, never by position or value.
- Invalid input is represented, never guessed: return a `SpanIssue`, exclude it from totals, surface it in the UI.
- Changing a date or time rule requires updating the README rules table and its tests in the same PR.

## SwiftUI rules
- Follow Apple's `swiftui-specialist` skill (installed locally in `.claude/skills/`) for any view change.
- Factor view sections into separate `View` structs with narrow inputs, not computed properties.
- Prefer key-path bindings over `Binding(get:set:)` closures.
- Do not use soft-deprecated APIs. The deployment target is iOS 17, so SDK 27-only APIs need availability checks.
- User-facing text lives in `LocalizedStringKey` literals or `SpanDisplay`; formatting lives in `TimesheetFormat`.

## Code style
- Named constants instead of magic numbers, owned by the type the concept belongs to.
- Declarations with two or more parameters: one parameter per line. Wrap long calls one argument per line.
- Short `guard` on one line; long `guard` conditions with `else` on its own line.
- Comments explain why, not what.

## Testing
- Test first for behaviour changes and bug fixes: reproduce with a failing test, then fix.
- Swift Testing only (`@Test`, `#expect`, `#require`). Parameterise repeated cases with `@Test(arguments:)`.
- Test helpers take `sourceLocation: SourceLocation = #_sourceLocation` and pass it to `#require`, with a message naming the bad input.
- Assertions must fail if the behaviour breaks. Avoid checks that pass regardless (for example, totals that do not depend on order).

## Git
- Branches: `type/short-kebab-description` (`feat`, `fix`, `refactor`, `test`, `docs`, `chore`).
- Commits: Conventional Commits, one purpose each, green at every commit.
- Pull requests use the template in `.github/`. Never push to or merge into `main` directly.

## Working agreement for agents
- Plan before editing; list the files you will touch.
- Keep changes small and scoped to the task. Do not refactor unrelated code.
- Show diffs for review; the developer builds, tests and commits.
