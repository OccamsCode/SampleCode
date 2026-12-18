---
phase: 04-swift-6-mode
plan: 01
subsystem: build settings, concurrency
tags: [swift-6, language-mode, swift-concurrency, build-settings]

requires:
  - phase: 03-background-work-on-purpose
    provides: No concurrency warnings with full checking and Approachable Concurrency on
provides:
  - Swift 6 mode for the app and both test targets, set once for the project
  - Concurrency mistakes fail the build
  - A recorded result for every screen on iPhone and iPad
affects: [05-sendable-in-poppify, 06-move-to-observable]

tech-stack:
  added: []
  patterns: ["Language mode set at project level, with no target-level copies"]

key-files:
  created: []
  modified:
    - Occcam News.xcodeproj/project.pbxproj

key-decisions:
  - "Set SWIFT_VERSION once for the project, and remove SWIFT_STRICT_CONCURRENCY because Swift 6 mode always checks fully"

patterns-established:
  - "After a change to concurrency settings, try every screen by hand: Swift 6 mode adds checks that only run in the app"

duration: about 29 minutes, including simulator checks and waiting for iPad access
started: 2026-12-18T18:04:16Z
completed: 2026-12-18T18:33:02Z
description: "The app and both test targets build in Swift 6 mode with no concurrency warnings and no code changes, and every screen was tried."
type: Summary
about: "Occam News"
---

# Phase 4 Plan 01: Swift 6 mode Summary

**The app and both test targets build in Swift 6 mode with no concurrency warnings and no Swift code changes, and every screen was tried on iPhone and iPad.**

## Performance

| Metric | Value |
|--------|-------|
| Duration | About 29 minutes, including simulator checks and waiting for iPad access |
| Commits | 2026-12-18 18:04 to 18:33 UTC |
| Tasks | 2 of 2 completed |
| Files | 1 modified |

## Acceptance Criteria Results

| Criterion | Status | Notes |
|-----------|--------|-------|
| AC-1: Every target is in Swift 6 mode | Pass | `-showBuildSettings` shows 6.0 and Approachable Concurrency YES for all three targets, in Debug and Release; no target-level copies remain |
| AC-2: Builds and passes, no concurrency warnings | Pass | Clean Debug and Release builds have 0 concurrency warnings; 37 of 37 tests pass |
| AC-3: The compiler rejects a concurrency mistake | Pass | A mutable global variable in a scratch copy: a warning in Swift 5 mode, a build error in Swift 6 mode |
| AC-4: Every screen works on iPhone and iPad | Pass | Every item in Task 2's list tried with the real key, and the error screen with a dummy key; no app crashes, no concurrency messages in the logs |

## Accomplishments

- Concurrency mistakes now stop the build, so they can't be merged unnoticed.
- No `@unchecked Sendable`, `nonisolated(unsafe)`, `@preconcurrency` or `assumeIsolated` was needed, because phases 1 to 3 fixed the causes.

## Task Commits

| Task | Commit | Description |
|------|--------|-------------|
| Plan | `651e808` | Plan phase 4 |
| Task 1 | `c914337` | Switch to Swift 6 mode |
| Task 2 | none | PR [OccamsCode/SampleCode#50](https://github.com/OccamsCode/SampleCode/pull/50) |

PAUL state: `c5d529f` (applied), plus the commit adding this summary.

## Decisions Made

| Decision | Rationale | Impact |
|----------|-----------|--------|
| One project-level `SWIFT_VERSION` | Six copies could drift apart | New targets inherit Swift 6 |
| Remove `SWIFT_STRICT_CONCURRENCY` | Swift 6 mode always checks fully | One less setting to explain |

## Deviations from Plan

None in scope. The review ran before the iPad checks instead of after, while waiting for access to the simulator.

**Skill audit:** all required skills invoked ✓ (`/swift-code-review`: written report, approve, included in the PR). `/mattpocock-skills:tdd` wasn't needed, because no bug was found to fix.

### Deferred Items

- The four loading placeholders share one ID, so SwiftUI logs a warning on each load (`NewsTabView.swift:36`). It was there before this change.

## Issues Encountered

| Issue | Resolution |
|-------|------------|
| Access to the iPad simulator timed out | Granted later, then the iPad checks were completed |
| Switching category twice very quickly on iPad showed a 429 error | GNews limits how often it can be called; the error screen handled it, and the category loaded a few seconds later |
| One football.london article stayed blank on iPhone | BBC articles loaded on both devices. Cause not confirmed, but it looks specific to that site |
| Safari's own process logged a fault during article checks | It also appeared while a BBC article loaded normally, and on 2026-12-15, before the migration. Not an app problem |

## Next Phase Readiness

**Ready:**
- Phase 6 (`@Observable`) only depends on this phase.
- Phase 5 (`Sendable` in Poppify) is optional: decide whether to do it or go straight to phase 6.

**Concerns:**
- CI's build workflow is still off. It needs Xcode 26 or later, because of `@concurrent`.

**Blockers:** None

---
*Built with PAUL Framework v1.4 · https://chrisai.cv/skool · https://youtube.com/@chris-ai-systems*
*Phase: 04-swift-6-mode, Plan: 01*
*Completed: 2026-12-18*
