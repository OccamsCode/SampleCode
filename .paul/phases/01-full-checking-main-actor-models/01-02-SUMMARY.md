---
phase: 01-full-checking-main-actor-models
plan: 02
subsystem: domain, search
tags: [dates, iso8601, search-history, tdd, concurrency]

requires:
  - phase: 01-01
    provides: full concurrency checking, so the new code is checked
provides:
  - Article dates read correctly in every region
  - Saved search history kept when a term is added before it loads
affects: [02-dependencies-without-global-state]

tech-stack:
  added: []
  patterns: ["Date(_:strategy: .iso8601) for dates from the API", "Chained storeTask for saves, as in bookmarks"]

key-files:
  created: []
  modified:
    - Occcam News/Core/Domain/DomainMapper.swift
    - Occcam News/Features/Search/Observables/SearchObservable.swift
    - AppTests/Core/DomainMapperTests/DomainMapperTests.swift
    - AppTests/Features/Search/SearchObservableTests.swift

key-decisions:
  - "Read API dates as ISO 8601 instead of a shared DateFormatter"
  - "Copy the bookmarks pattern for search history instead of sharing code yet"

patterns-established:
  - "Each save waits for the load and earlier saves, and loading merges with terms added meanwhile"

duration: about 30 minutes
started: 2026-12-17T18:05:00Z
completed: 2026-12-17T18:42:43Z
description: "Article dates are read correctly in every region, and saved search history is no longer lost when a term is added before it loads."
type: Summary
about: "Occam News"
---

# Phase 1 Plan 02: Article dates and search history Summary

**Article dates are read correctly in every region, and saved search history is no longer lost when a term is added before it loads. Each fix started with a failing test.**

## Performance

| Metric | Value |
|--------|-------|
| Duration | About 30 minutes, including review and simulator checks |
| Commits | 2026-12-17 18:15 to 18:22 UTC |
| Tasks | 3 of 3 completed |
| Files modified | 4 (2 app, 2 test) |

## Acceptance Criteria Results

| Criterion | Status | Notes |
|-----------|--------|-------|
| AC-1: Dates are correct in every region | Pass | Failed in a Thai region before the fix (dated 1480); passes in UK, Thai and Saudi regions |
| AC-2: Unreadable dates are handled as before | Pass | An unreadable date still gives the current time |
| AC-3: Early searches keep the saved history | Pass | Screen and file both have "new", "one", "two" |
| AC-4: Merged history keeps its rules | Pass | Limit kept, and a term saved with different capitals appears once, at the top |

## Accomplishments

- Fixed wrong article dates in regions with other calendars, and stopped creating a formatter per article (mapping 10 articles went from about 3 ms to 0.1 ms in a scratch test).
- Fixed the same lost-data flaw in search history that PR 45 fixed for bookmarks.
- 5 new tests; all 34 tests pass, and the 12 history and bookmark tests passed 20 runs in a row.

## Task Commits

| Task | Commit | Description |
|------|--------|-------------|
| Task 1: Dates | `1a9b9cb` | Read article dates correctly in every region |
| Task 2: Search history | `16ada3a` | Keep saved search history when a term is added before it loads |
| Task 3: Review and PR | none | PR [OccamsCode/SampleCode#47](https://github.com/OccamsCode/SampleCode/pull/47) |

PAUL state: `8ff6040` (applied), plus the commit adding this summary.

## Files Created/Modified

| File | Change | Purpose |
|------|--------|---------|
| `Occcam News/Core/Domain/DomainMapper.swift` | Modified | ISO 8601 parsing in place of a per-article `DateFormatter` |
| `Occcam News/Features/Search/Observables/SearchObservable.swift` | Modified | Injectable history store; load merges, saves wait in order |
| `AppTests/Core/DomainMapperTests/DomainMapperTests.swift` | Modified | 2 date tests |
| `AppTests/Features/Search/SearchObservableTests.swift` | Modified | 3 history tests and a temporary-file helper |

## Decisions Made

None beyond the plan.

## Deviations from Plan

| Type | Count | Impact |
|------|-------|--------|
| Process | 1 | The AC-4 tests were written after the fix; they were then shown to fail with the fix removed |

**Skill audit:** all required skills invoked ✓ (`/mattpocock-skills:tdd` before the fixes, `/swift-code-review` with a written report before the PR).

**Code review:** approve, no blockers. It noted two pre-existing points and one suggestion, recorded as deferred issues in STATE.md.

### Deferred Items

- A normal test run can't catch the date bug returning; a test plan with a Thai configuration would. Best done when CI is back.
- Tapping "Clear" before saved history loads brings the saved terms back (pre-existing, very unlikely).

## Issues Encountered

| Issue | Resolution |
|-------|------------|
| The simulator had shut down, so the first data backup saved nothing | Backed up after it booted, before using the app; the files matched the earlier backup, and were restored afterwards |

## Next Phase Readiness

**Ready:**
- Phase 1 is complete. Phase 2 targets the 6 remaining warnings.

**Concerns:**
- CI's build workflow is still off.

**Blockers:** None

---
*Built with PAUL Framework v1.4 · https://chrisai.cv/skool · https://youtube.com/@chris-ai-systems*
*Phase: 01-full-checking-main-actor-models, Plan: 02*
*Completed: 2026-12-17*
