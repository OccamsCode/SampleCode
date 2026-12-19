---
phase: 06-move-to-observable
plan: 01
subsystem: ui, state
tags: [swiftui, observable, state, previews]

requires:
  - phase: 01-full-checking-main-actor-models
    provides: UI models that are @MainActor as whole types
provides:
  - Three @Observable UI models that read no files until asked
  - AsyncContentView and LoadableObject without ObservableObject
affects: [06-02]

tech-stack:
  added: []
  patterns: ["Views own models with @State and share them with .environment(_:)"]

key-files:
  created: []
  modified:
    - Occcam News/Features/Bookmarks/Observables/ArticleBookmarkObservable.swift
    - Occcam News/Features/Search/Observables/SearchObservable.swift
    - Occcam News/Features/TopHeadlines/Observables/ArticleListViewObservable.swift
    - Occcam News/Shared/DesignSystem/Components/AsyncContentView.swift
    - Occcam News/Core/Store/DataStore.swift
    - Occcam News/App/RootContentView.swift

key-decisions:
  - "The bookmarks model stores any Store<[Article]>, so it's no longer generic"

patterns-established:
  - "A model's init only assigns values; a load function that is safe to repeat is called from .task"
  - "Saving loads first, so a partial list never replaces the saved one"

started: 2026-12-19T14:27:36Z
completed: 2026-12-19T16:25:53Z
description: "The three UI models use @Observable, read no files when created, and the article previews work again."
type: Summary
about: "Occam News"
---

# Phase 6 Plan 01: Move to @Observable Summary

**The three UI models use `@Observable`, read no files when created, and the article previews work again.**

## Acceptance Criteria Results

| Criterion | Status | Notes |
|-----------|--------|-------|
| AC-1: Creating a model reads no files | Pass | New tests for bookmarks and history, each seen failing first |
| AC-2: Saved data is still never lost | Pass | Adding before loading keeps the older items, for both models |
| AC-3: The models use @Observable | Pass | No old types remain; clean Debug and Release builds have no concurrency warnings; 43 of 43 tests pass |
| AC-4: The app works as before | Pass, with sample articles | Not checked with live articles, and an iPad search that returns results wasn't tried. See Issues |

Tried on iPhone Air: headlines, category change, search, history, bookmarks from both lists, filtering, relaunch and the error screen.
Tried on iPad: sidebar, category change, refresh, bookmarks, and a search with no results.
The iPhone's bookmarks, history and settings were restored and match their backup.

## Task Commits

| Task | Commit | Description |
|------|--------|-------------|
| Task 1: Make the models cheap to create | `5e98f24` | Read saved bookmarks and history only when asked |
| Task 2: Move to @Observable | `d3b819b` | Models, views, `Store` and the SwiftUI rules |
| Task 3: Try, review and open the PR | None | [OccamsCode/SampleCode#52](https://github.com/OccamsCode/SampleCode/pull/52) |

## Decisions Made

None beyond the plan.

## Deviations from Plan

- **Sample articles instead of live ones.** GNews rejected the API key, so the app was tried with a scratch copy that returns sample articles. That copy isn't in the repository.
- **06-02's premise was wrong.** Its request counts came from a test that set the category on the model directly. With real taps, each change sent one request on both devices. The 429 seen on iPad in phase 4 is unexplained again.
- **SwiftLint wasn't run**, because it isn't installed here.

**Better than planned:** the list, bookmarks, news and search previews all crash on `main`, and all render now.

**Skill audit:** all required skills invoked ✓ (`/mattpocock-skills:tdd`; `/swift-code-review`: written report, approve).

### Deferred Items

No new ones. The review repeated two already listed: "Clear" before history loads, and placeholders sharing one ID.

## Issues Encountered

| Issue | Resolution |
|-------|------------|
| GNews answers 401: the key "doesn't match any account" | Open. The key needs replacing in `Secrets.xcconfig`, then live articles can be checked |

## Next Phase Readiness

**Ready:** PR 52 can be merged.

**Concerns:** decide whether 06-02 is still needed. If it's dropped, this is the last plan of the phase and the milestone.

**Blockers:** None

---
*Built with PAUL Framework v1.4 · https://chrisai.cv/skool · https://youtube.com/@chris-ai-systems*
*Phase: 06-move-to-observable, Plan: 01*
*Completed: 2026-12-19*
