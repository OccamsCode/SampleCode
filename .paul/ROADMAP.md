---
description: "Occam News — milestone and phase structure"
type: Roadmap
about: "Occam News"
---

# Roadmap: Occam News

## Overview

Occam News shows how a modern SwiftUI app is designed, built and tested. Work is grouped into milestones, and every step is its own pull request that leaves the app working.

## Current Milestone

**v0.4 Warning-Free Build** (v0.4.0)
Status: All phases complete
Phases: 2 of 2 complete

The project builds with no warnings, and new ones can't slip in.

## Phases

| Phase | Name | Plans | Status | Completed |
|-------|------|-------|--------|-----------|
| 7 | Remove the causes | 1/1 | ✅ Complete | 2026-12-22 |
| 8 | Keep it that way | 1/1 | ✅ Complete | 2026-12-23 |

## Phase Details

### Phase 7: Remove the causes

**Goal:** Clean Debug and Release builds show no Swift or SwiftLint warnings.
**Depends on:** Nothing
**Scope:** The 7 warnings found on 2026-12-22, with Xcode 26.1 and SwiftLint 0.65.1:

| Warning | Where | Fix |
|---------|-------|-----|
| `ContentUnavailableView` is deprecated (4) | `BPContentUnavailableView.swift` | Delete the file; only its own previews use it |
| Old `NavigationLink` initialiser (1) | `MenuItemView.swift` | Delete the fallback for iOS 15 and earlier in `SideBarContentView.swift`, with `NavigationLinkView` and `ListRowView`; the app needs iOS 17 |
| `line_length` (1) | `NewsRepository.swift:35` | Shorten the line from 123 characters to 120 or fewer |
| `legacy_swiftui_aspect_ratio` (1) | `ArticleRowView.swift:86` | Use `scaledToFit()` or `scaledToFill()` |

Try the iPad sidebar and the article images afterwards.

**Plans:**
- [x] 07-01: Remove the causes of all 7 warnings

### Phase 8: Keep it that way

**Goal:** Swift warnings fail the build, and CI builds and tests every PR.
**Depends on:** Phase 7
**Scope:** Turn CI's build workflow back on with Xcode 26 or later, and make its check required again. SwiftLint's warnings fail CI but not builds in Xcode, where its errors already do. CI has no real GNews key, so its requests don't use the daily limit.

**Plans:**
- [x] 08-01: Fail on Swift warnings, and require CI on every PR

### Constraints

- Fix causes and never silence warnings, as in v0.3
- Xcode's "Metadata extraction skipped" notice stays: the app doesn't use App Intents
- Replacing `NavigationView` in the iPhone tabs isn't included. Xcode doesn't warn about it yet

## Completed Milestones

<details>
<summary>v0.3 Swift 6 Migration - 2026-12-22 (6 phases)</summary>

| Phase | Name | Plans | Completed |
|-------|------|-------|-----------|
| 1 | Full checking and main-actor models | 2/2 | 2026-12-17 |
| 2 | Dependencies without global state | 1/1 | 2026-12-17 |
| 3 | Background work on purpose | 1/1 | 2026-12-17 |
| 4 | Swift 6 mode | 1/1 | 2026-12-18 |
| 5 | Sendable in Poppify | 2/2 | 2026-12-18 |
| 6 | Move to @Observable | 2/2 | 2026-12-20 |

Full details: [v0.3.0 roadmap](milestones/v0.3.0-ROADMAP.md)

</details>

---
*Roadmap created: 2026-12-16*
*Last updated: 2026-12-23 after Phase 8*
