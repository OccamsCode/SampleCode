---
phase: 03-background-work-on-purpose
plan: 01
subsystem: networking, concurrency
tags: [concurrent, approachable-concurrency, swift-concurrency, tdd]

requires:
  - phase: 02-dependencies-without-global-state
    provides: NewsRepository as a Sendable struct with an injectable processor
provides:
  - Fetching headlines and searching are @concurrent, so decoding and mapping always run in the background
  - Tests that fail if decoding moves to the main thread
  - Approachable Concurrency on for all three targets, with no concurrency warnings
affects: [04-swift-6-mode]

tech-stack:
  added: []
  patterns: ["@concurrent on the implementation, not the protocol requirement", "Thread-recording test double made Sendable with OSAllocatedUnfairLock"]

key-files:
  created: [AppTests/Core/RepositoryTests/RepositoryThreadingTests.swift]
  modified:
    - Occcam News/Core/Repository/NewsRepository.swift
    - Occcam News.xcodeproj/project.pbxproj

key-decisions:
  - "Mark the implementation @concurrent, and leave the protocols alone so preview and test doubles choose where they run"
  - "Turn on Approachable Concurrency at project level, so every target inherits it"

patterns-established:
  - "Work that must stay off the main thread says so with @concurrent, and has a test that runs with Approachable Concurrency on"

duration: about 20 minutes, including review and simulator checks
started: 2026-12-17T21:04:01Z
completed: 2026-12-17T21:21:52Z
description: "Decoding stays off the main thread because the repository is @concurrent, a test guards it, and Approachable Concurrency is on."
type: Summary
about: "Occam News"
---

# Phase 3 Plan 01: Background work on purpose Summary

**Fetching headlines and searching are `@concurrent`, two tests fail if decoding ever moves to the main thread, and Approachable Concurrency is on for all three targets with no concurrency warnings.**

## Performance

| Metric | Value |
|--------|-------|
| Duration | About 20 minutes, including review and simulator checks |
| Commits | 2026-12-17 21:04 to 21:21 UTC |
| Tasks | 3 of 3 completed |
| Files | 2 modified, 1 created |

## Acceptance Criteria Results

| Criterion | Status | Notes |
|-----------|--------|-------|
| AC-1: Decoding stays off the main thread | Pass | Both new tests pass, from a `@MainActor` test class |
| AC-2: The tests catch the regression | Pass | With Approachable Concurrency on and no `@concurrent`, each test failed: decoding ran on the main thread |
| AC-3: Approachable Concurrency on, no warnings | Pass | `-showBuildSettings` shows YES, Swift 5.0 and full checking for all three targets; clean build has 0 concurrency warnings; Release build succeeds |
| AC-4: The app works as before | Pass | 37 of 37 tests pass; headlines, switching to Technology and searching work on the iPhone Air simulator with the real key |

## Accomplishments

- Decoding and mapping run in the background because the code says so, not because of a build-setting default.
- The tests were written first and seen to fail, one slice at a time, so they prove they catch the problem.
- Approachable Concurrency, Apple's recommended setting for Swift 6.2, is on before the move to Swift 6 mode.

## Task Commits

| Task | Commit | Description |
|------|--------|-------------|
| Plan | `5a2f89d` | Plan phase 3 |
| Task 1 | `f1f9420` | Keep decoding off the main thread on purpose |
| Task 2 | `38c13b8` | Turn on Approachable Concurrency |
| Task 3 | none | PR [OccamsCode/SampleCode#49](https://github.com/OccamsCode/SampleCode/pull/49) |

PAUL state: `2b2c3f0` (applied), plus the commit adding this summary.

## Decisions Made

| Decision | Rationale | Impact |
|----------|-----------|--------|
| `@concurrent` on `NewsRepository`'s methods, not on the protocol requirements | Where a method runs belongs to the implementation | Preview and test repositories stay simple |

## Deviations from Plan

None. The red step used a command-line override for Approachable Concurrency, as the plan allowed.

**Skill audit:** all required skills invoked ✓ (`/mattpocock-skills:tdd`: red then green for each test; `/swift-code-review`: written report, approve, included in the PR).

**Code review:** approve, no blockers. One suggestion: the tests watch the decoding step, which also covers mapping because both run in the same function with no `await` between them. If mapping moves into its own `async` function, it needs its own `@concurrent` and test.

### Deferred Items

None new.

## Issues Encountered

| Issue | Resolution |
|-------|------------|
| In the simulator, the first search text was lost while the field moved into place | Typed again once it was focused; not an app problem |
| The checksum comparison after restoring data reported a difference | Only the line order differed; each file compared byte for byte with its backup and matched |

## Next Phase Readiness

**Ready:**
- Phase 4 can switch to Swift 6 mode: full checking and Approachable Concurrency already give no warnings.

**Concerns:**
- CI's build workflow is still off.
- SwiftLint isn't installed locally, so its build step only prints a notice.

**Blockers:** None

---
*Built with PAUL Framework v1.4 · https://chrisai.cv/skool · https://youtube.com/@chris-ai-systems*
*Phase: 03-background-work-on-purpose, Plan: 01*
*Completed: 2026-12-17*
