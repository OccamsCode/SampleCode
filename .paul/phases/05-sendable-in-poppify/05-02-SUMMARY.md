---
phase: 05-sendable-in-poppify
plan: 02
subsystem: networking, concurrency
tags: [poppify, sendable, errors, swift-concurrency]

requires:
  - phase: 05-01
    provides: Poppify 1.2.0, with Sendable value types
provides:
  - The app on Poppify 1.2.0
  - NewsClient stores its environment
  - "NewsError, the app's own response errors"
affects: [06-move-to-observable]

tech-stack:
  added: []
  patterns: ["The app owns the errors for checks it makes itself"]

key-files:
  created:
    - Occcam News/Core/Repository/NewsError.swift
    - AppTests/Core/NewsErrorTests.swift
  modified:
    - Occcam News/Core/Network/Client/NewsClient.swift
    - Occcam News/Core/Repository/NewsRepository.swift
    - Occcam News.xcodeproj/project.pbxproj

key-decisions:
  - "Status code and decoding errors belong to the app, because the app makes those checks"

patterns-established:
  - "Run tests on the iPad simulator, so the iPhone simulator's saved data isn't touched"

duration: about 15 minutes, 2026-12-18 22:11 to 22:26 UTC
started: 2026-12-18T22:11:45Z
completed: 2026-12-18T22:26:17Z
description: "The app uses Poppify 1.2.0, stores its environment in NewsClient, and has its own response errors with the same messages."
type: Summary
about: "Occam News"
---

# Phase 5 Plan 02: Poppify 1.2.0 in the app Summary

**The app uses Poppify 1.2.0, stores its environment in `NewsClient`, and has its own response errors with the same messages.**

## Performance

| Metric | Value |
|--------|-------|
| Duration | About 15 minutes, 2026-12-18 22:11 to 22:26 UTC |
| Tasks | 3 of 3 completed |
| Files | 2 created, 6 modified, not counting PAUL's own |

## Acceptance Criteria Results

| Criterion | Status | Notes |
|-----------|--------|-------|
| AC-1: The app owns its response errors, with the same messages | Pass | Tests check both messages against fixed text, and both errors through the repository |
| AC-2: NewsClient stores the environment | Pass | Clean Debug and Release builds in Swift 6 mode have 0 concurrency warnings; no `@preconcurrency` or `@unchecked` |
| AC-3: The app works as before | Pass | 39 of 39 tests pass. Headlines, a category change and a search load articles; the error screen reads "Invalid Response StatusCode 400" with a dummy key |

## Accomplishments

- `NewsClient` makes its environment once, so the workaround from phase 2 is gone.
- The app no longer depends on two errors that Poppify 1.1.1 removed.

## Task Commits

| Task | Commit | Description |
|------|--------|-------------|
| Task 1 | `80bec54` | Give the app its own response errors |
| Task 2 | `14648aa` | Move to Poppify 1.2.0 and store the environment |
| Task 3 | none | PR [OccamsCode/SampleCode#51](https://github.com/OccamsCode/SampleCode/pull/51) |

PAUL state: `186b0a7` (applied), plus the commit adding this summary.

## Decisions Made

| Decision | Rationale | Impact |
|----------|-----------|--------|
| Status code and decoding errors belong to the app | The app makes those checks, not Poppify | `RequestError` now only describes failed requests |

## Deviations from Plan

None in scope. `Package.resolved` changed along with the pinned version, which the plan's file list didn't mention.

**From 05-01:** 1.2.0 also changed how Poppify joins paths and adds query-item secrets. Both of the app's request paths start with "/" and both requests have parameters, so neither change affects it.

**Skill audit:** all required skills invoked ✓ (`/mattpocock-skills:tdd`: red then green for each test; `/swift-code-review`: written report, approve, included in the PR).

### Deferred Items

- The repository's functions return a `Result` but always throw their errors, so callers handle a failure that never comes (`NewsRepository.swift:12`). It was there before this change.

## Issues Encountered

None.

## Next Phase Readiness

**Ready:** phase 6 (`@Observable`), the last phase of the milestone.

**Concerns:** CI's build workflow is still off. It needs Xcode 26 or later, because of `@concurrent`.

**Blockers:** None

---
*Built with PAUL Framework v1.4 · https://chrisai.cv/skool · https://youtube.com/@chris-ai-systems*
*Phase: 05-sendable-in-poppify, Plan: 02*
*Completed: 2026-12-18*
