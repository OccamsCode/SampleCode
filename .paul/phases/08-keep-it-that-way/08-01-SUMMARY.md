---
phase: 08-keep-it-that-way
plan: 01
subsystem: build, ci
tags: [github-actions, xcode, swiftlint, warnings, tests]

requires:
  - phase: 07-remove-the-causes
    provides: "A build with no warnings"
provides:
  - Swift warnings fail every build
  - A required CI check on every pull request into main
affects: [every later pull request]

tech-stack:
  added: []
  patterns: ["CI uses fixed versions of Xcode, iOS and SwiftLint"]

key-files:
  created: []
  modified:
    - Occcam News.xcodeproj/project.pbxproj
    - .github/workflows/GitHubActions.yml
    - Occcam News/Core/Network/RequestSpacer.swift
    - Occcam News/Core/Repository/NewsRepository.swift
    - AppTests/App/CategoryChangeTests.swift
    - AppTests/Core/Mocks.swift

key-decisions:
  - "SwiftLint's warnings fail CI, not builds in Xcode"
  - "CI runs on GitHub's Intel Macs"

patterns-established:
  - "Tests decide when requests may start, with ControlledSpacer, instead of relying on the Mac's speed"

started: 2026-12-22T23:27:04Z
completed: 2026-12-23T01:27:59Z
description: "Swift warnings fail the build, and CI lints, builds and tests every pull request before it can merge."
type: Summary
about: "Occam News"
---

# Phase 8 Plan 01: Keep it that way Summary

**Swift warnings fail the build, and CI lints, builds and tests every pull request before it can merge.**

## Acceptance Criteria Results

| Criterion | Status | Notes |
|-----------|--------|-------|
| AC-1: Swift warnings fail the build | Pass | An unused constant fails Debug and Release. An unused constant and an old `NavigationLink` were both reported as errors |
| AC-2: CI checks every pull request | Pass | Two passing runs in a row: lint, both builds and 47 of 47 tests, with Xcode 26.2 and SwiftLint 0.65.1 |
| AC-3: SwiftLint's warnings only fail in CI | Pass | A line that's too long fails the lint step, but the app still builds. Tried locally with the workflow's own commands |
| AC-4: A pull request can't merge without passing | Pass | "Build and test" is required, for admins too. GitHub blocks the PR while the check runs. A failed check wasn't tried |

Xcode 26.2 reported no warnings that 26.1 didn't. A run takes about 15 minutes.

## Task Commits

| Task | Commit | Description |
|------|--------|-------------|
| Task 1: Make Swift warnings fail the build | `15b20ea`, `98d2549` | The author's reordered setting, then the new one |
| Task 2: Rewrite the CI workflow | `f299f20`, `3b4975b`, `c54724a` | The workflow, then two changes to suit GitHub's Macs |
| Task 3: Turn CI on and make it required | `6e44924` | The test fix, plus settings on GitHub |

All in [OccamsCode/SampleCode#57](https://github.com/OccamsCode/SampleCode/pull/57), which becomes one commit on `main` when it's squashed.

## Decisions Made

| Decision | Rationale | Impact |
|----------|-----------|--------|
| SwiftLint's warnings fail CI only | Style problems shouldn't stop the app running | They show in Xcode, and must be fixed before merging |
| Use GitHub's Intel Macs | No Apple silicon Mac was free in two attempts of 15 minutes each | Runs start within seconds but are slow. GitHub will drop Intel at some point |

## Deviations from Plan

- **Intel Macs instead of Apple silicon**, agreed with the author.
- **App and test code changed**, which the plan ruled out. CI showed that `CategoryChangeTests` assumed three changes take under a second. `RequestSpacer` now has a protocol, so the test decides when requests start. The app behaves the same.
- **CI waits for the simulators.** One run failed because they weren't ready within Xcode's usual 60 seconds.
- **The check was made required after two passes, not one**, because GitHub's Macs vary so much in speed.
- **An edit by the author to `PROJECT.md`** was committed with the workflow by mistake. It's correct and stays.

**Correction to the plan:** it said the code wasn't the cause of either failed run on 2026-12-15. One failed because the old workflow used a retired version of `actions/cache`. The other found no free Mac.

**Skill audit:** the plan needed no skills, but the test fix changed Swift code. `/swift-code-review`: written report in the PR, approve. The old test was seen failing before the fix.

### Deferred Items

- `RepositoryRequestLimitTests` still measures real time, so a long enough stall could fail it. It has passed in all three runs that reached the tests.

## Issues Encountered

| Issue | Resolution |
|-------|------------|
| No Apple silicon Mac free | Moved to Intel |
| A test failed when the Mac stalled for about 7 seconds | Test rewritten |
| Simulators slow to start | CI waits for them |

## Next Phase Readiness

**Ready:** this was the last plan of phase 8 and of the milestone. PR 57 can be merged once its check passes.

**Concerns:** if GitHub's Intel Macs run short too, no pull request can merge until a run gets through.

**Blockers:** None

---
*Built with PAUL Framework v1.4 · https://chrisai.cv/skool · https://youtube.com/@chris-ai-systems*
*Phase: 08-keep-it-that-way, Plan: 01*
*Completed: 2026-12-23*
