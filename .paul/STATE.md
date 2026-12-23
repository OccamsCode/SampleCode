---
description: "Occam News — current position and accumulated context"
type: ProjectState
about: "Occam News"
---

# Project State

## Project Reference

See: .paul/PROJECT.md (updated 2026-12-23)

**Core value:** People assessing my work can see how I design, build and test a modern SwiftUI app, using Apple's own frameworks.
**Current focus:** Finish v0.4 Warning-Free Build; both phases are done

## Current Position

Milestone: v0.4 Warning-Free Build
Version: v0.4.0
Phase: 8 of 8 (Keep it that way), the second of two in this milestone — Complete
Plan: 08-01 complete
Status: Milestone ready to complete, once PR 57 is merged
Last activity: 2026-12-23 01:27 — Phase 8 complete

Progress:
- v0.4 Warning-Free Build: [██████████] 100% (2 of 2 phases)
- Phase 7: [██████████] 100% (1 of 1 plan)
- Phase 8: [██████████] 100% (1 of 1 plan)

## Loop Position

Current loop state:
```
PLAN ──▶ APPLY ──▶ UNIFY
  ✓        ✓        ✓     [Phase 8 complete]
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
| Phase 8: SwiftLint's warnings fail CI, not builds in Xcode | 8 | Style problems never stop the app running, but can't be merged |
| Phase 8: CI runs on GitHub's Intel Macs | 8 | Runs start quickly and take about 15 minutes |

### Deferred Issues

| Issue | Origin | Effort | Revisit |
|-------|--------|--------|---------|
| Correct "Occcam News" to "Occam News" | Init | M | Now unblocked |
| Update the README's framework rule | Init | S | Any time |
| `PlistStore.load()` hides read errors, so one unreadable file can be overwritten | Phase 1 | S | Now unblocked |
| Date test only fails in regions like Thailand; add a test plan with a Thai configuration | Phase 1 | S | Any time: CI is back on |
| Tapping "Clear" before saved history loads brings the saved terms back | Phase 1 | S | Low priority |
| Loading placeholders share one ID, so SwiftUI logs a warning on each load | Phase 4 | S | Any time |
| A very wide article image pushes its row's text off the screen, on iPhone and iPad | Phase 7 | S | Soon: readers can see it. `minWidth: 0` on the image's frame should fix it |
| `MenuItem.ListView` takes a closure for its rows, but only one kind is left | Phase 7 | S | Any time |
| The repository's functions return a `Result` but always throw their errors | Phase 5 | S | Any time |
| Poppify isn't ready for Swift 6 mode itself: the closure client's completion and its URLSession test stub | Phase 5 | S | Any time |
| `RepositoryRequestLimitTests` measures real time, so a slow Mac could fail it | Phase 8 | S | If it ever fails in CI |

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
| /swift-code-review (07-01) | ✓ | Written report: approve |
| /swift-code-review (08-01) | ✓ | Written report: approve. Needed after all, for the test fix |

### Blockers/Concerns

| Blocker | Impact | Resolution Path |
|---------|--------|-----------------|
| Every pull request needs a free Intel Mac from GitHub, and GitHub will drop Intel at some point | A shortage would block merging | Move to Apple silicon when it's easier to get |
| The GNews key allows 100 requests a day | Repeated live checks can use it up | Use `RateLimitedClient` or sample articles for testing |
| SwiftLint is a manual install on this Mac: Homebrew has no ready-made version for Intel | It won't update itself, and another version may report differently | Download new versions from its GitHub releases |

### Git State

Branch: ci/fail-on-warnings (08-01), PR 57 open
Merged PRs: 46 and 47 (phase 1), 48 (phase 2), 49 (phase 3), 50 (phase 4), 51 (phase 5, with OccamsCode/Poppify 14 and 13), 52 and 53 (phase 6), 56 (phase 7)
Milestone PRs: 54 (v0.3 completed), 55 (v0.4 created)
Tag: 0.3.0, on `ba877fa`
Feature branches merged locally: none; `main` only changes through PRs

## Session Continuity

Last session: 2026-12-23 01:27
Stopped at: Phase 8 complete
Next action: Merge PR 57, then run /paul:complete-milestone
Resume file: .paul/phases/08-keep-it-that-way/08-01-SUMMARY.md

---
*STATE.md — Updated after every significant action*
