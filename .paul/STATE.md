---
description: "Occam News — current position and accumulated context"
type: ProjectState
about: "Occam News"
---

# Project State

## Project Reference

See: .paul/PROJECT.md (updated 2026-12-17)

**Core value:** People assessing my work can see how I design, build and test a modern SwiftUI app, using Apple's own frameworks.
**Current focus:** v0.3 Swift 6 Migration, phase 4

## Current Position

Milestone: v0.3 Swift 6 Migration (v0.3.0)
Phase: 4 of 6 (Swift 6 mode)
Plan: 04-01 applied, PR open
Status: APPLY complete, ready for UNIFY
Last activity: 2026-12-18 18:33 — Applied plan 04-01, PR open

Progress:
- Milestone: [█████░░░░░] 50% (3 of 6 phases)
- Phase 4: [░░░░░░░░░░] 0%

## Loop Position

Current loop state:
```
PLAN ──▶ APPLY ──▶ UNIFY
  ✓        ✓        ○     [Applied, ready for UNIFY]
```

## Accumulated Context

### Decisions

| Decision | Phase | Impact |
|----------|-------|--------|
| Add `@concurrent` before turning on Approachable Concurrency | 3 | Otherwise decoding silently moves to the main thread |
| Phase 3: `@concurrent` goes on implementations, with a test run under Approachable Concurrency | 3 | Off-main work is stated in code and guarded |
| Never commit to `main` | All | Create a branch before any commit, including PAUL's own |
| Phase 1: UI models are `@MainActor` as whole types, with no `nonisolated` members | 1 | New UI models follow the same shape |
| Phase 1: leave warnings visible, never silence them | 1 | Fix causes, not symptoms |
| Phase 2: dependencies are passed through initialisers, created once in `OCNApp` | 2 | No global dependency state; tests build what they need |
| Phase 2: store `Sendable` values and build Poppify types on demand | 2 | No `@preconcurrency`; phase 5 is optional |

### Deferred Issues

| Issue | Origin | Effort | Revisit |
|-------|--------|--------|---------|
| Correct "Occcam News" to "Occam News" | Init | M | After the Swift 6 milestone |
| Update the README's framework rule | Init | S | Any time |
| `PlistStore.load()` hides read errors, so one unreadable file can be overwritten | Phase 1 | S | Now unblocked |
| Date test only fails in regions like Thailand; add a test plan with a Thai configuration | Phase 1 | S | When CI is back on |
| Tapping "Clear" before saved history loads brings the saved terms back | Phase 1 | S | Low priority |
| Loading placeholders share one ID, so SwiftUI logs a warning on each load | Phase 4 | S | Any time |
| Turn CI's build workflow back on, with Xcode 26 or later (`@concurrent` needs it) | Before init | S | After the week of 2026-12-15 |

### Skill Audit

| Expected | Invoked | Notes |
|----------|---------|-------|
| /swift-code-review (01-01) | Partly | Context script and concurrency reference used; no written report |
| /mattpocock-skills:tdd (01-02) | ✓ | |
| /swift-code-review (01-02) | ✓ | Written report: approve |
| /swift-code-review (02-01) | ✓ | Written report: approve, in PR 48 |
| /mattpocock-skills:tdd (03-01) | ✓ | Red then green for each test |
| /swift-code-review (03-01) | ✓ | Written report: approve |
| /swift-code-review (04-01) | ✓ | Written report: approve |

### Blockers/Concerns

| Blocker | Impact | Resolution Path |
|---------|--------|-----------------|
| Phase 1: CI's build workflow is off | PRs rely on local builds and tests | Turn it back on after this week |

### Git State

Branch: refactor/swift-6-mode (PR open)
Merged PRs: 46 and 47 (phase 1), 48 (phase 2), 49 (phase 3)
Feature branches merged locally: none; `main` only changes through PRs

## Session Continuity

Last session: 2026-12-18 18:33
Stopped at: Plan 04-01 applied, PR open
Next action: /paul:unify .paul/phases/04-swift-6-mode/04-01-PLAN.md
Resume file: .paul/phases/04-swift-6-mode/04-01-PLAN.md

---
*STATE.md — Updated after every significant action*
