---
phase: 02-dependencies-without-global-state
plan: 01
subsystem: networking, dependencies
tags: [sendable, dependency-injection, swift-concurrency, packages]

requires:
  - phase: 01-full-checking-main-actor-models
    provides: full concurrency checking and main-actor UI models
provides:
  - NewsClient and NewsRepository as Sendable structs, passed through initialisers
  - No Injection or Swifter packages
  - Zero concurrency warnings with full checking, and no escape hatches
affects: [03-background-work-on-purpose, 04-swift-6-mode, 05-sendable-in-poppify]

tech-stack:
  added: []
  removed: [Injection 0.1.0, Swifter 1.5.0]
  patterns: ["Composition root in OCNApp", "Store Sendable values and build non-Sendable library types on demand"]

key-files:
  created: [AppTests/Core/NewsClientTests.swift]
  modified:
    - Occcam News/Core/Network/Client/NewsClient.swift
    - Occcam News/Core/Repository/NewsRepository.swift
    - Occcam News/OCNApp.swift
    - Occcam News/App/RootContentView.swift
    - AppTests/Core/Mocks.swift
    - AppTests/Core/RepositoryTests/TopHeadlinesRepositoryTests.swift
    - AppTests/Core/RepositoryTests/SearchRepositoryTests.swift
    - Occcam News.xcodeproj/project.pbxproj
  deleted: [Occcam News/Core/Network/Utilities/Injection/InjectedValues+Extension.swift]

key-decisions:
  - "No @preconcurrency import: NewsClient stores the key and a URLSession, and builds Poppify's environment on demand"
  - "Create the repository once in OCNApp, not in RootContentView"

patterns-established:
  - "Dependencies are passed through initialisers; tests build what they need instead of replacing globals"

duration: about 30 minutes, including review and simulator checks
started: 2026-12-17T19:31:13Z
completed: 2026-12-17T19:59:27Z
description: "Dependencies are passed through initialisers as Sendable structs, Injection and Swifter are removed, and the app has no concurrency warnings."
type: Summary
about: "Occam News"
---

# Phase 2 Plan 01: Dependencies without global state Summary

**The client and repository are `Sendable` structs passed through initialisers, Injection and Swifter are removed, and the app builds with full concurrency checking and no warnings, with no escape hatches.**

## Performance

| Metric | Value |
|--------|-------|
| Duration | About 30 minutes, including review and simulator checks |
| Commits | 2026-12-17 19:31 to 19:40 UTC |
| Tasks | 3 of 3 completed |
| Files | 9 modified, 1 created, 1 deleted |

## Acceptance Criteria Results

| Criterion | Status | Notes |
|-----------|--------|-------|
| AC-1: No global dependency state | Pass | No Injection imports or `@Injected`; setup file deleted; repository created once in `OCNApp` |
| AC-2: Only Poppify remains | Pass | Project file lost 34 lines and gained none; a build with a fresh package folder fetched only Poppify |
| AC-3: No warnings, no escape hatches | Pass | 0 concurrency warnings; no `@preconcurrency`, `@unchecked Sendable` or `nonisolated(unsafe)` |
| AC-4: Requests and results unchanged | Pass | 35 of 35 tests pass; the new test checks HTTPS, `gnews.io` and the `apikey` query item |
| AC-5: The app works as before | Pass | Headlines, switching category and search work on the iPhone Air simulator with the real key |

## Accomplishments

- Removed the cause of the last 6 concurrency warnings; there are now none.
- Avoided `@preconcurrency` entirely, which the discovery expected to need until Poppify adds `Sendable`.
- Repository tests are simpler: each builds a repository from a one-line mock client.
- The app no longer prints the end of the API key at launch.

## Task Commits

| Task | Commit | Description |
|------|--------|-------------|
| Plan | `1545379` | Plan phase 2 |
| Task 1 | `dd21d1c` | Pass the client and repository through initialisers |
| Task 2 | `3b7b01a` | Remove the Injection and Swifter packages |
| Task 3 | none | PR [OccamsCode/SampleCode#48](https://github.com/OccamsCode/SampleCode/pull/48) |

PAUL state: `c5bb8e0` (applied), plus the commit adding this summary.

## Decisions Made

| Decision | Rationale | Impact |
|----------|-----------|--------|
| `NewsClient` stores plain values and builds Poppify's environment on demand | Avoids `@preconcurrency`, so the compiler checks everything | Phase 5 is no longer needed to remove an escape hatch |

## Deviations from Plan

| Type | Count | Impact |
|------|-------|--------|
| Auto-fixed | 2 | The new test first used `await` where it wasn't allowed, then where it wasn't needed |
| Wording | 2 | A commit message guessed at Swifter's purpose, and the PR claimed this branch built in Swift 6; both corrected before or just after pushing |

**Skill audit:** all required skills invoked ✓ (`/swift-code-review` with a written report, included in the PR). `/mattpocock-skills:tdd` didn't apply: no behaviour changed apart from removing a log line.

**Code review:** approve, no findings. It checked that reading the key at launch doesn't break CI: without a key file the project supplies a placeholder, so the app launches and requests fail as before.

### Deferred Items

None new.

## Issues Encountered

| Issue | Resolution |
|-------|------------|
| The simulator was off | Booted it before backing up; data matched the earlier backup and was restored afterwards |

## Next Phase Readiness

**Ready:**
- Phase 3 can mark fetching, decoding and mapping `@concurrent` on `NewsRepository`, now a plain `Sendable` struct.

**Concerns:**
- Phase 5's stated goal, removing `@preconcurrency`, no longer applies; its description needs updating.
- CI's build workflow is still off.

**Blockers:** None

---
*Built with PAUL Framework v1.4 · https://chrisai.cv/skool · https://youtube.com/@chris-ai-systems*
*Phase: 02-dependencies-without-global-state, Plan: 01*
*Completed: 2026-12-17*
