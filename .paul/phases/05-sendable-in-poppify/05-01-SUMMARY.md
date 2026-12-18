---
phase: 05-sendable-in-poppify
plan: 01
subsystem: networking, concurrency
tags: [poppify, sendable, swift-package, release]

requires:
  - phase: 04-swift-6-mode
    provides: Swift 6 mode, which makes storing a non-Sendable environment a build error
provides:
  - Poppify 1.2.0, with Sendable value types
  - Fixes for dropped query-item secrets and path joining in Poppify
  - "headerPrecedence on Poppify's three client protocols"
affects: [05-02, 06-move-to-observable]

tech-stack:
  added: []
  patterns: ["Poppify changes go through a PR and a release before the app uses them"]

key-files:
  created:
    - "Poppify: Tests/PoppifyTests/SendableTests.swift"
  modified:
    - "Poppify: Sources/Poppify/Enums/HTTP.swift, Secret.swift, HeaderPrecedence.swift"
    - "Poppify: Sources/Poppify/Models/EnvironmentInfo.swift"
    - "Poppify: Sources/Poppify/Protocols/Requestable.swift"

key-decisions:
  - "Include fix/ai-suggested-fixes in 1.2.0, merged before the Sendable change"

patterns-established:
  - "Only add Sendable to value types: adding it to protocols would break classes that conform to them"

duration: includes waiting for approvals and queued GitHub builds
started: 2026-12-18T20:00:16Z
completed: 2026-12-18T22:11:45Z
description: "Poppify 1.2.0 is released: its value types are Sendable, and it fixes dropped query-item secrets and path joining."
type: Summary
about: "Occam News"
---

# Phase 5 Plan 01: Sendable in Poppify Summary

**Poppify 1.2.0 is released: its value types are `Sendable`, and it fixes dropped query-item secrets and path joining.**

## Acceptance Criteria Results

| Criterion | Status | Notes |
|-----------|--------|-------|
| AC-1: The value types are Sendable | Pass | All seven types gave a warning in the new tests before the change, and none do after it; no `@unchecked` |
| AC-2: Existing users aren't affected | Pass, with a change | Two sample packages build unchanged in Swift 5 and 6 mode. The added fixes do change three protocols, see Deviations |
| AC-3: 1.2.0 is released | Pass | A new package resolved 1.2.0 to the merged commit, `4a3c0b5`, and built with no warnings |

All 59 Poppify tests pass locally, and GitHub's build passed on both PRs before each merge.

## Commits (in Poppify)

| Change | Commit | PR |
|--------|--------|----|
| Fix dropped query-item secrets and path joining | `2888689` | [OccamsCode/Poppify#14](https://github.com/OccamsCode/Poppify/pull/14) |
| Make the value types Sendable | `4a3c0b5` | [OccamsCode/Poppify#13](https://github.com/OccamsCode/Poppify/pull/13) |

Release: [1.2.0](https://github.com/OccamsCode/Poppify/releases/tag/1.2.0)

## Decisions Made

| Decision | Rationale | Impact |
|----------|-----------|--------|
| Include the local branch `fix/ai-suggested-fixes`, merged first | The user's choice at the release checkpoint | 1.2.0 contains fixes as well as `Sendable` |
| Fix the empty path before releasing | The path fix turned `/graphql` into `/graphql/` | Fixed test first, in PR 14 |

## Deviations from Plan

**Scope addition, requested by the user:** the plan left the three local commits out, and said no protocol would change. They are now in 1.2.0:
- A query-item secret is no longer dropped when a request has no parameters.
- A path without a leading slash joins correctly to the base path.
- The three client protocols gain `headerPrecedence`, with a default, so existing clients build unchanged.

The user's local Poppify checkout wasn't changed.

**Skill audit:** all required skills invoked ✓ (`/swift-code-review`: a written report for each PR, both approve).

### Deferred Items

- Poppify itself isn't ready for Swift 6 mode: the closure-based client's completion isn't `@Sendable` (`URLSession+Extension.swift:38`), and the `URLSession` tests use shared mutable state (`URLSessionExtensionTests.swift:16`).

## Issues Encountered

| Issue | Resolution |
|-------|------------|
| GitHub's macOS builds were queued for a while | Waited for each result before merging |

## Next Phase Readiness

**Ready:** plan 05-02 can move the app to 1.2.0.

**Concerns:** the 05-02 prototype used a stand-in without the added fixes, so check the app's request URLs against the real 1.2.0.

**Blockers:** None

---
*Built with PAUL Framework v1.4 · https://chrisai.cv/skool · https://youtube.com/@chris-ai-systems*
*Phase: 05-sendable-in-poppify, Plan: 01*
*Completed: 2026-12-18*
