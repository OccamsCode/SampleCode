---
phase: 01-full-checking-main-actor-models
plan: 01
subsystem: concurrency
tags: [swift-concurrency, mainactor, strict-concurrency, swiftui]

requires: []
provides:
  - Full concurrency checking, as warnings, for all three targets
  - LoadableObject and all three UI models isolated to the main actor as a whole
affects: [02-dependencies-without-global-state, 01-02]

tech-stack:
  added: []
  patterns: ["Whole-type @MainActor on UI models, with no nonisolated members"]

key-files:
  created: []
  modified:
    - Occcam News.xcodeproj/project.pbxproj
    - Occcam News/Shared/DesignSystem/Components/AsyncContentView.swift
    - Occcam News/Features/TopHeadlines/Observables/ArticleListViewObservable.swift
    - AppTests/Core/ControlledRepository.swift

key-decisions:
  - "Set SWIFT_STRICT_CONCURRENCY once at project level, so every target inherits it"
  - "Leave the 6 remaining warnings visible instead of silencing them"

patterns-established:
  - "UI models are @MainActor as a whole type"

duration: about 10 minutes of applying, plus review and simulator checks
started: 2026-12-16T22:25:00Z
completed: 2026-12-17T16:56:48Z
description: "Full concurrency checking is on for all targets, and the UI models are fully on the main actor; warnings fell from 12 to 6."
type: Summary
about: "Occam News"
---

# Phase 1 Plan 01: Full checking and main-actor models Summary

**Full concurrency checking is on for all three targets, and `LoadableObject` and the UI models are fully on the main actor. Concurrency warnings fell from 12 to the 6 that phase 2 removes.**

## Performance

| Metric | Value |
|--------|-------|
| Duration | About 10 minutes of applying, then review and simulator checks |
| Commits | 2026-12-16 22:27 to 22:35 UTC |
| Tasks | 3 of 3 completed |
| Files modified | 4 code and project files (7 lines added, 4 removed) |

## Acceptance Criteria Results

| Criterion | Status | Notes |
|-----------|--------|-------|
| AC-1: Full checking is on for every target | Pass | `-showBuildSettings` shows `complete` and Swift 5.0 for all three targets, Debug and Release |
| AC-2: UI state is protected by the main actor | Pass | All three models and `LoadableObject` are `@MainActor`; no `nonisolated` left in app or test code |
| AC-3: Only phase 2's warnings remain | Pass | Exactly 6: four static values in `InjectedValues+Extension.swift`, two "sending 'self.repository'" |
| AC-4: The app behaves as before | Pass | 29 of 29 tests pass; headlines, category switch, bookmarks, search and clearing a search tried on the iPhone Air simulator |

## Accomplishments

- The compiler now reports concurrency problems in all three targets, without changing the Swift version.
- Removed the early attempt's `nonisolated` workaround, which switched off protection for state the views read.
- Fixed the four test warnings caused by a helper added in PR 45.

## Task Commits

| Task | Commit | Description |
|------|--------|-------------|
| Docs (before Task 1) | `2c8e26d` | PAUL project files and the Swift 6 discovery |
| Tasks 1 and 2 | `7b0b73e` | Full checking, and main-actor isolation |
| Task 3 | none | Review, simulator check, PR [OccamsCode/SampleCode#46](https://github.com/OccamsCode/SampleCode/pull/46) |

PAUL state: `649a7c6` (applied), plus the commit adding this summary.

## Files Created/Modified

| File | Change | Purpose |
|------|--------|---------|
| `Occcam News.xcodeproj/project.pbxproj` | Modified | `SWIFT_STRICT_CONCURRENCY = complete` in the project-level Debug and Release configurations |
| `Occcam News/Shared/DesignSystem/Components/AsyncContentView.swift` | Modified | `LoadableObject` is `@MainActor`; `phase` is no longer `nonisolated` |
| `Occcam News/Features/TopHeadlines/Observables/ArticleListViewObservable.swift` | Modified | Class-level `@MainActor` in place of two method-level ones |
| `AppTests/Core/ControlledRepository.swift` | Modified | `allowLateResponseToArrive()` is `@MainActor`, like `waitUntil` |

## Decisions Made

None beyond the plan.

## Deviations from Plan

| Type | Count | Impact |
|------|-------|--------|
| Extra checks | 1 | A Release build was also run; it succeeded |
| Process | 2 | Tasks 1 and 2 share one commit; PAUL's state got its own commit |
| Skill gap | 1 | See below |

**Skill audit:** `/swift-code-review` was only partly followed. Its context script ran and its concurrency reference was checked against the change, and nothing needed fixing, but no written review report was produced. Recorded in STATE.md.

**Also fixed:** after PR 45 the simulator's selected category had been restored to the wrong settings file. It was put back to Sports, and the stray setting removed.

### Deferred Items

None new.

## Issues Encountered

| Issue | Resolution |
|-------|------------|
| The PR's `Label-PR` check hadn't reported when the PR opened | It has since passed |

## Next Phase Readiness

**Ready:**
- Plan 01-02 (article dates and search history) can start once PR 46 is merged; its code will be checked fully.
- Phase 2 has a clear target: the 6 remaining warnings.

**Concerns:**
- CI's build workflow is still off, so the PR relies on local builds and tests.

**Blockers:** None

---
*Built with PAUL Framework v1.4 · https://chrisai.cv/skool · https://youtube.com/@chris-ai-systems*
*Phase: 01-full-checking-main-actor-models, Plan: 01*
*Completed: 2026-12-17*
