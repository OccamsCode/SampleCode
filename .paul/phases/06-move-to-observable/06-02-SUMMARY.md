---
phase: 06-move-to-observable
plan: 02
subsystem: networking, ui
tags: [swiftui, concurrency, actor, rate-limit, gnews]

requires:
  - phase: 06-move-to-observable
    provides: "@Observable UI models (06-01)"
provides:
  - Requests spaced to fit GNews's limit of one per second
  - One owner for the selected category
affects: [later networking work]

tech-stack:
  added: []
  patterns: ["RequestSpacer, an actor, decides when each request may start"]

key-files:
  created:
    - Occcam News/Core/Network/RequestSpacer.swift
    - AppTests/Core/RepositoryTests/RepositoryRequestLimitTests.swift
    - AppTests/App/CategoryChangeTests.swift
  modified:
    - Occcam News/Core/Repository/NewsRepository.swift
    - Occcam News/App/RootContentView.swift
    - Occcam News/Features/TopHeadlines/Observables/ArticleListViewObservable.swift
    - Occcam News/Features/TopHeadlines/Views/NewsTabView.swift
    - AppTests/Core/Mocks.swift

key-decisions:
  - "Space requests for the Free plan's limit, even if a paid plan allows more"
  - "Don't cancel a load when headlines disappear"

patterns-established:
  - "Test request behaviour with RateLimitedClient, which needs no network or API key"

started: 2026-12-19T23:12:49Z
completed: 2026-12-20T00:12:55Z
description: "Quick category changes and refreshes stay within GNews's limit, and the selected category has one owner."
type: Summary
about: "Occam News"
---

# Phase 6 Plan 02: Keep requests within GNews's limit Summary

**Quick category changes and refreshes stay within GNews's limit of one request per second, and the selected category has one owner.**

## Acceptance Criteria Results

| Criterion | Status | Notes |
|-----------|--------|-------|
| AC-1: Quick changes stay within the limit | Pass | Tested in both layouts with a mocked client. Tapping three categories quickly on iPad skipped the middle one and showed the last |
| AC-2: A single change isn't delayed | Pass | One request per change in the app, sent straight away. No test checks the timing |
| AC-3: The choice is still remembered | Pass | After relaunching on both devices, and after resizing the iPad window to the iPhone layout and back |
| AC-4: Older responses still can't replace newer ones | Pass | Both existing tests pass |

All 47 tests pass, four of them new, and each new test was seen failing first. Clean Debug and Release builds have no concurrency warnings.
The app was tried with sample articles and the same limit. No request was rejected.
On 2026-12-22 it was also tried with live articles and a new key: headlines, category change and search on iPhone, and quick category changes on iPad. GNews never answered 429.

## Task Commits

| Task | Commit | Description |
|------|--------|-------------|
| Task 1: Space out requests | `3d16037` | `RequestSpacer`, used by `NewsRepository` |
| Task 2: Give the category one owner | `6f495fd` | The app's saved setting owns it |
| Task 3: Try, review and open the PR | None | [OccamsCode/SampleCode#53](https://github.com/OccamsCode/SampleCode/pull/53) |

## Decisions Made

| Decision | Rationale | Impact |
|----------|-----------|--------|
| Don't cancel a load when headlines disappear | It would stop iPhone headlines loading when people switch tabs | On iPad, leaving headlines can make the next request wait about a second longer |

## Deviations from Plan

- **Spacer tests go through `NewsRepository`** with real one-second waits, so there's no `RequestSpacerTests.swift`. The spacer's interval can be passed in.
- **iPhone checks used a temporary simulator**, because the usual one was in use.
- **An unused `horizontalSizeClass` was removed from `NewsTabView`.** Nothing had read it since PR 27 in December 2023.

**Skill audit:** all required skills invoked ✓ (`/mattpocock-skills:tdd`; `/swift-code-review`: written report, approve).

### Deferred Items

None new.

## Issues Encountered

| Issue | Resolution |
|-------|------------|
| GNews rejects the local API key (401) | Fixed on 2026-12-22 with a new key. It allows 100 requests a day |

## Next Phase Readiness

**Ready:** this was the last plan of phase 6 and of the Swift 6 milestone. PR 53 can be merged.

**Concerns:** CI's build workflow is still off.

**Blockers:** None

---
*Built with PAUL Framework v1.4 · https://chrisai.cv/skool · https://youtube.com/@chris-ai-systems*
*Phase: 06-move-to-observable, Plan: 02*
*Completed: 2026-12-20*
