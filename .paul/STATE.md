---
description: "Occam News — current position and accumulated context"
type: ProjectState
about: "Occam News"
---

# Project State

## Project Reference

See: .paul/PROJECT.md (updated 2026-12-24)

**Core value:** People assessing my work can see how I design, build and test a modern SwiftUI app, using Apple's own frameworks.
**Current focus:** Choose the next milestone

## Current Position

Milestone: Awaiting next milestone
Version: v0.4.0
Phase: None active
Plan: None
Status: Milestone v0.4 Warning-Free Build complete — ready for next
Last activity: 2026-12-24 22:02 — Fixed very wide article images

Progress:
- v0.4 Warning-Free Build: [██████████] 100% ✓

## Loop Position

Current loop state:
```
PLAN ──▶ APPLY ──▶ UNIFY
  ○        ○        ○     [Milestone complete - ready for next]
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
| Phase 8: CI runs on GitHub's Intel Macs | 8 | Runs take about 15 minutes once a Mac is free |

### Deferred Issues

| Issue | Origin | Effort | Revisit |
|-------|--------|--------|---------|
| Correct "Occcam News" to "Occam News" | Init | M | Now unblocked |
| Update the README's framework rule | Init | S | Any time |
| `PlistStore.load()` hides read errors, so one unreadable file can be overwritten | Phase 1 | S | Now unblocked |
| Date test only fails in regions like Thailand; add a test plan with a Thai configuration | Phase 1 | S | Any time: CI is back on |
| Tapping "Clear" before saved history loads brings the saved terms back | Phase 1 | S | Low priority |
| Loading placeholders share one ID, so SwiftUI logs a warning on each load | Phase 4 | S | Any time |
| On iPad, the hidden part of a tall or wide article image takes taps meant for other cards, so tapping one card's bookmark can open another article | Wide image fix | S | Next: readers can meet it |
| `MenuItem.ListView` takes a closure for its rows, but only one kind is left | Phase 7 | S | Any time |
| The repository's functions return a `Result` but always throw their errors | Phase 5 | S | Any time |
| Poppify isn't ready for Swift 6 mode itself: the closure client's completion and its URLSession test stub | Phase 5 | S | Any time |
| `RepositoryRequestLimitTests` measures real time, so a slow Mac could fail it | Phase 8 | S | If it ever fails in CI |
| CI only runs `AppTests`: `BehaviourTests` is empty, and starting its UI test runner timed out once | v0.4 completion | S | When the first UI test is added |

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
| /mattpocock-skills:tdd (wide image fix) | ✓ | Red then green |
| /swift-code-review (wide image fix) | ✓ | Written report: approve |

### Blockers/Concerns

| Blocker | Impact | Resolution Path |
|---------|--------|-----------------|
| Every pull request needs a free Intel Mac from GitHub, and GitHub will drop Intel at some point | It has happened once: the run on `main` after PR 57 was dropped after 15 minutes without starting. On a pull request, that blocks merging | Re-run the job. If it keeps happening, compare with Apple silicon again |
| The GNews key allows 100 requests a day | Repeated live checks can use it up | Use `RateLimitedClient` or sample articles for testing |
| SwiftLint is a manual install on this Mac: Homebrew has no ready-made version for Intel | It won't update itself, and another version may report differently | Download new versions from its GitHub releases |

### Git State

Branch: fix/wide-article-images, outside any milestone
Merged PRs: 46 and 47 (phase 1), 48 (phase 2), 49 (phase 3), 50 (phase 4), 51 (phase 5, with OccamsCode/Poppify 14 and 13), 52 and 53 (phase 6), 56 (phase 7), 57 (phase 8)
Milestone PRs: 54 (v0.3 completed), 55 (v0.4 created), 58 (v0.4 completed)
Tag: 0.3.0, on `ba877fa`. 0.4.0, on `9557dce`
Feature branches merged locally: none; `main` only changes through PRs

## Session Continuity

Last session: 2026-12-24 22:02
Stopped at: Milestone v0.4 Warning-Free Build complete
Next action: Run /paul:discuss-milestone or /paul:milestone
Resume file: .paul/MILESTONES.md

---
*STATE.md — Updated after every significant action*
