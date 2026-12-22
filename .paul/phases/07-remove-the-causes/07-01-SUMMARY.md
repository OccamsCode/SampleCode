---
phase: 07-remove-the-causes
plan: 01
subsystem: ui, build
tags: [swiftui, swiftlint, warnings, cleanup]

requires:
  - phase: 04-swift-6-mode
    provides: "No concurrency warnings, so only 7 others were left"
provides:
  - Debug and Release builds with no Swift or SwiftLint warnings
affects: [08-keep-it-that-way]

tech-stack:
  added: []
  patterns: []

key-files:
  deleted:
    - Occcam News/Shared/DesignSystem/Components/BPContentUnavailableView.swift
  modified:
    - Occcam News/App/SideBarContentView.swift
    - Occcam News/Shared/DesignSystem/Components/MenuItemView.swift
    - Occcam News/Core/Repository/NewsRepository.swift
    - Occcam News/Features/TopHeadlines/Views/ArticleRowView.swift

key-decisions: []
patterns-established: []

started: 2026-12-22T22:54:46Z
completed: 2026-12-22T23:17:28Z
description: "All 7 Swift and SwiftLint warnings are gone because their causes are, and the app works as before."
type: Summary
about: "Occam News"
---

# Phase 7 Plan 01: Remove the causes Summary

**All 7 Swift and SwiftLint warnings are gone because their causes are, and the app works as before.**

## Acceptance Criteria Results

| Criterion | Status | Notes |
|-----------|--------|-------|
| AC-1: No warnings | Pass | Clean Debug (with test targets) and Release builds, with Xcode 26.1 and SwiftLint 0.65.1. Nothing is silenced |
| AC-2: The iPad sidebar works as before | Pass | Search, Saved, Business and Science open and are highlighted. Science was still chosen after relaunching |
| AC-3: Article images look as before | Pass | Same as `main` in screenshots: three image shapes on iPad, two on iPhone |

All 47 tests pass, including the threading tests. The app was tried with sample articles, not live ones.
Xcode's "Metadata extraction skipped" notice remains, as agreed.

## Task Commits

| Task | Commit | Description |
|------|--------|-------------|
| Task 1: Delete the unused code | `41bcdd1` | Five deprecation warnings; 5 lines added, 228 removed |
| Task 2: Fix what SwiftLint reports | `53eb295` | A long line split, and `scaledToFill()` for article images |
| Task 3: Try, review and open the PR | None | [OccamsCode/SampleCode#56](https://github.com/OccamsCode/SampleCode/pull/56) |

## Decisions Made

None: the plan was followed as written.

## Deviations from Plan

None.

**Skill audit:** all required skills invoked ✓ (`/swift-code-review`: written report, approve). `/mattpocock-skills:tdd` didn't apply, because no behaviour changed.

### Deferred Items

- A very wide article image pushes its row's text off the screen, on iPhone and iPad. `main` does the same. Setting `minWidth: 0` on the image's frame should fix it, but hasn't been tried.
- `MenuItem.ListView` takes a closure for its rows, but only one kind is left.

## Issues Encountered

None in the app.

## Next Phase Readiness

**Ready:** the build has no Swift warnings, so phase 8 can turn them into errors.

**For phase 8:** SwiftLint's errors already fail the build, as a scratch copy showed. Only its warnings still need a decision.

**Concerns:** CI's build workflow is still off.

**Blockers:** None

---
*Built with PAUL Framework v1.4 · https://chrisai.cv/skool · https://youtube.com/@chris-ai-systems*
*Phase: 07-remove-the-causes, Plan: 01*
*Completed: 2026-12-22*
