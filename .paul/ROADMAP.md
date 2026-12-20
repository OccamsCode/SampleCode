---
description: "Occam News — milestone and phase structure"
type: Roadmap
about: "Occam News"
---

# Roadmap: Occam News

## Overview

Move the app to Swift 6 in small steps, so each kind of work runs in the right place and the compiler can check it. Every step is its own pull request and leaves the app working.

## Current Milestone

**v0.3 Swift 6 Migration** (v0.3.0)
Status: All phases complete
Phases: 6 of 6 complete

## Phases

This is an outline from the [Swift 6 discovery](../docs/discovery/swift6-concurrency/DISCOVERY.md). `/paul:plan` confirms each phase and adds its plans.

| Phase | Name | Plans | Status | Completed |
|-------|------|-------|--------|-----------|
| 1 | Full checking and main-actor models | 2/2 | ✅ Complete | 2026-12-17 |
| 2 | Dependencies without global state | 1/1 | ✅ Complete | 2026-12-17 |
| 3 | Background work on purpose | 1/1 | ✅ Complete | 2026-12-17 |
| 4 | Swift 6 mode | 1/1 | ✅ Complete | 2026-12-18 |
| 5 | Sendable in Poppify | 2/2 | ✅ Complete | 2026-12-18 |
| 6 | Move to @Observable | 2/2 | ✅ Complete | 2026-12-20 |

## Phase Details

### Phase 1: Full checking and main-actor models

**Goal:** Full concurrency checking is on as warnings, and the three UI models and `LoadableObject` are `@MainActor`.
**Depends on:** Nothing
**Scope:** Also fix article dates in regions with other calendars, and stop search history being overwritten before it loads.

**Plans:**
- [x] 01-01: Turn on full checking, and put the UI models on the main actor
- [x] 01-02: Fix article dates and search history

### Phase 2: Dependencies without global state

**Goal:** Dependencies are passed through initialisers, and the client and repository are `Sendable` structs.
**Depends on:** Phase 1
**Scope:** Remove Injection and Swifter.

**Plans:**
- [x] 02-01: Pass dependencies through initialisers, and remove Injection and Swifter

### Phase 3: Background work on purpose

**Goal:** Fetching, decoding and mapping are `@concurrent`, with a test that decoding stays off the main thread. Then Approachable Concurrency is turned on.
**Depends on:** Phase 2

**Plans:**
- [x] 03-01: Test and mark decoding `@concurrent`, then turn on Approachable Concurrency

### Phase 4: Swift 6 mode

**Goal:** All three targets build in Swift 6 mode with no concurrency warnings, and every screen has been tried.
**Depends on:** Phase 3

**Plans:**
- [x] 04-01: Switch to Swift 6 mode, and try every screen

### Phase 5: Sendable in Poppify

**Goal:** Poppify's value types are `Sendable`, so the app can store its environment directly.
**Depends on:** Phase 4
**Note:** Most of this work is in the Poppify repository. Phase 2 avoided `@preconcurrency import` by storing only plain values in `NewsClient`, and this phase lets it store Poppify's environment instead of building it on demand.

**Plans:**
- [x] 05-01: Make Poppify's value types `Sendable`, and release 1.2.0
- [x] 05-02: Move the app to Poppify 1.2.0, with its own response errors

### Phase 6: Move to @Observable

**Goal:** The UI models use `@Observable`, and `AsyncContentView` no longer needs `ObservableObject`.
**Depends on:** Phase 4
**Scope:** Also keep quick category changes within GNews's limit of one request per second.

**Plans:**
- [x] 06-01: Make the models cheap to create, then move them to `@Observable`
- [x] 06-02: Keep quick category changes within GNews's limit

---
*Roadmap created: 2026-12-16*
