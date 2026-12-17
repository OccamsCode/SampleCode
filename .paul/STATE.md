---
description: "Occam News — current position and accumulated context"
type: ProjectState
about: "Occam News"
---

# Project State

## Project Reference

See: .paul/PROJECT.md (updated 2026-12-17)

**Core value:** People assessing my work can see how I design, build and test a modern SwiftUI app, using Apple's own frameworks.
**Current focus:** v0.3 Swift 6 Migration, phase 2

## Current Position

Milestone: v0.3 Swift 6 Migration (v0.3.0)
Phase: 2 of 6 (Dependencies without global state) — In progress
Plan: 02-01 applied, awaiting UNIFY
Status: APPLY complete, ready for UNIFY
Last activity: 2026-12-17 19:40 — Applied .paul/phases/02-dependencies-without-global-state/02-01-PLAN.md: 3 of 3 tasks passed

Progress:
- Milestone: [██░░░░░░░░] 17% (1 of 6 phases)
- Phase 2: [░░░░░░░░░░] 0%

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
| Never commit to `main` | All | Create a branch before any commit, including PAUL's own |
| Phase 1: UI models are `@MainActor` as whole types, with no `nonisolated` members | 1 | New UI models follow the same shape |
| Phase 1: leave remaining warnings visible, never silence them | 1 | Phase 2 must remove the 6 warnings' causes |
| Phase 1: read API dates as ISO 8601 | 1 | No per-article formatters; correct in every region |

### Deferred Issues

| Issue | Origin | Effort | Revisit |
|-------|--------|--------|---------|
| Correct "Occcam News" to "Occam News" | Init | M | After the Swift 6 milestone |
| Update the README's framework rule | Init | S | Any time |
| `PlistStore.load()` hides read errors, so one unreadable file can be overwritten | Phase 1 | S | After phase 2 |
| Date test only fails in regions like Thailand; add a test plan with a Thai configuration | Phase 1 | S | When CI is back on |
| Tapping "Clear" before saved history loads brings the saved terms back | Phase 1 | S | Low priority |
| Turn CI's build workflow back on | Before init | S | After the week of 2026-12-15 |

### Skill Audit (Phase 1)

| Expected | Invoked | Notes |
|----------|---------|-------|
| /swift-code-review (01-01) | Partly | Context script and concurrency reference used; no written report |
| /mattpocock-skills:tdd (01-02) | ✓ | |
| /swift-code-review (01-02) | ✓ | Written report: approve |

### Blockers/Concerns

| Blocker | Impact | Resolution Path |
|---------|--------|-----------------|
| Phase 1: CI's build workflow is off | PRs rely on local builds and tests | Turn it back on after this week |

### Git State

Branch: refactor/remove-injection
Phase 1 PRs: 46 and 47, both merged
Feature branches merged locally: none; `main` only changes through PRs

## Session Continuity

Last session: 2026-12-17 19:40
Stopped at: Plan 02-01 applied
Next action: Run /paul:unify .paul/phases/02-dependencies-without-global-state/02-01-PLAN.md
Resume file: .paul/phases/02-dependencies-without-global-state/02-01-PLAN.md

---
*STATE.md — Updated after every significant action*
