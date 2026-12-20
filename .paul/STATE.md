---
description: "Occam News — current position and accumulated context"
type: ProjectState
about: "Occam News"
---

# Project State

## Project Reference

See: .paul/PROJECT.md (updated 2026-12-20)

**Core value:** People assessing my work can see how I design, build and test a modern SwiftUI app, using Apple's own frameworks.
**Current focus:** Finish v0.3 Swift 6 Migration; all phases are done

## Current Position

Milestone: v0.3 Swift 6 Migration (v0.3.0)
Phase: 6 of 6 (Move to @Observable) — Complete
Plan: 06-02 complete
Status: Milestone ready to complete, once PR 53 is merged
Last activity: 2026-12-20 00:12 — Phase 6 complete

Progress:
- Milestone: [██████████] 100% (6 of 6 phases)
- Phase 6: [██████████] 100% (2 of 2 plans)

## Loop Position

Current loop state:
```
PLAN ──▶ APPLY ──▶ UNIFY
  ✓        ✓        ✓     [Phase 6 complete]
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
| Phase 2: store `Sendable` values, with no `@preconcurrency` | 2 | Since phase 5, Poppify's value types can be stored too |
| Phase 4: Swift 6 mode is set once, at project level | 4 | New targets inherit it; concurrency mistakes fail the build |
| Phase 5: Poppify's `fix/ai-suggested-fixes` goes into 1.2.0, merged before the `Sendable` change | 5 | 1.2.0 also fixes dropped query-item secrets and path joining, and adds `headerPrecedence` to the clients |
| Phase 5: the app owns its status code and decoding errors, in `NewsError` | 5 | `RequestError` only describes failed requests |
| Phase 6: a model's `init` only assigns; loading is a repeatable function called from `.task` | 6 | `@State` can recreate models without reading files |
| Phase 6: requests are spaced for GNews's Free plan, one per second | 6 | Quick taps no longer end in a 429 |
| Phase 6: the saved setting is the only owner of the selected category | 6 | One model handles every category |

### Deferred Issues

| Issue | Origin | Effort | Revisit |
|-------|--------|--------|---------|
| Correct "Occcam News" to "Occam News" | Init | M | After the Swift 6 milestone |
| Update the README's framework rule | Init | S | Any time |
| `PlistStore.load()` hides read errors, so one unreadable file can be overwritten | Phase 1 | S | Now unblocked |
| Date test only fails in regions like Thailand; add a test plan with a Thai configuration | Phase 1 | S | When CI is back on |
| Tapping "Clear" before saved history loads brings the saved terms back | Phase 1 | S | Low priority |
| Loading placeholders share one ID, so SwiftUI logs a warning on each load | Phase 4 | S | Any time |
| The repository's functions return a `Result` but always throw their errors | Phase 5 | S | Any time |
| Poppify isn't ready for Swift 6 mode itself: the closure client's completion and its URLSession test stub | Phase 5 | S | Any time |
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
| /swift-code-review (05-01) | ✓ | Written report: approve |
| /mattpocock-skills:tdd (05-02) | ✓ | Red then green for each test |
| /swift-code-review (05-02) | ✓ | Written report: approve |
| /mattpocock-skills:tdd (06-01) | ✓ | Red then green for each test |
| /swift-code-review (06-01) | ✓ | Written report: approve |
| /mattpocock-skills:tdd (06-02) | ✓ | Red then green for each test |
| /swift-code-review (06-02) | ✓ | Written report: approve |

### Blockers/Concerns

| Blocker | Impact | Resolution Path |
|---------|--------|-----------------|
| Phase 1: CI's build workflow is off | PRs rely on local builds and tests | Turn it back on after this week |
| GNews rejects the local API key (401, "doesn't match any account") | Phase 6 was tried with sample articles, not live ones | Put the current key in `Secrets.xcconfig` |

### Git State

Branch: fix/request-limit (06-02), PR 53 open
Merged PRs: 46 and 47 (phase 1), 48 (phase 2), 49 (phase 3), 50 (phase 4), 51 (phase 5, with OccamsCode/Poppify 14 and 13), 52 (06-01)
Feature branches merged locally: none; `main` only changes through PRs

## Session Continuity

Last session: 2026-12-20 00:12
Stopped at: Phase 6 complete
Next action: Merge PR 53, then run /paul:complete-milestone
Resume file: .paul/phases/06-move-to-observable/06-02-SUMMARY.md

---
*STATE.md — Updated after every significant action*
