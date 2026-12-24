---
description: "Occam News — log of completed milestones"
type: Milestones
about: "Occam News"
---

# Milestones

Completed milestone log for this project.

| Milestone | Completed | Duration | Stats |
|-----------|-----------|----------|-------|
| v0.4 Warning-Free Build | 2026-12-24 | 2 days | 2 phases, 2 plans |
| v0.3 Swift 6 Migration | 2026-12-22 | 6 days | 6 phases, 9 plans |

---

## ✅ v0.4 Warning-Free Build

**Completed:** 2026-12-24
**Duration:** 2 days, from 2026-12-22 to 2026-12-23, when the last pull request was merged.

The project builds with no Swift or SwiftLint warnings, and a pull request that adds one can't be merged.

### Stats

| Metric | Value |
|--------|-------|
| Phases | 2 |
| Plans | 2 |
| Swift and Xcode project files changed | 9 |
| Pull requests | 2 (56 and 57) |
| Unit tests | 47, all passing |

### Key Accomplishments

- All 7 warnings are gone because their causes are; none is silenced
- About 220 lines of unused code deleted, including fallbacks for iOS 15 and earlier
- Swift warnings fail every build, in Debug and Release
- CI lints, builds and tests every pull request, and must pass before merging
- CI uses fixed versions of Xcode, iOS and SwiftLint, so results don't change by themselves
- Fixed along the way: a category test that failed on slow Macs

### Key Decisions

- SwiftLint's warnings fail CI, not builds in Xcode
- CI runs on GitHub's Intel Macs, because no Apple silicon one was free

### Links

- [Roadmap at completion](milestones/v0.4.0-ROADMAP.md)

---

## ✅ v0.3 Swift 6 Migration

**Completed:** 2026-12-22
**Duration:** 6 days, from 2026-12-16 to 2026-12-22. The last plan was finished on 2026-12-20, and the live check on 2026-12-22.

The app builds in Swift 6 mode, with work kept off the main actor unless it needs to be there, and the compiler checks it.

### Stats

| Metric | Value |
|--------|-------|
| Phases | 6 |
| Plans | 9 |
| Swift and Xcode project files changed | 32 |
| Pull requests | 8 in this repository (46 to 53), 2 in Poppify |
| Unit tests | 47, all passing |

### Key Accomplishments

- All three targets are in Swift 6 mode with no concurrency warnings, and without `@preconcurrency`, `@unchecked Sendable` or `nonisolated(unsafe)`
- UI models are `@MainActor` as whole types and use `@Observable`; other code is nonisolated by default
- Fetching, decoding and mapping are `@concurrent`, and tests fail if decoding moves to the main thread
- Dependencies are passed through initialisers; the Injection and Swifter packages are gone
- Poppify 1.2.0 is released with `Sendable` value types, and fixes for query-item secrets and path joining
- Requests stay within GNews's limit of one per second
- Fixed along the way: article dates in some regions, search history lost when a term was added early, and article previews that crashed

### Key Decisions

- Nonisolated by default, with `@MainActor` only on UI models
- Fix the causes of concurrency warnings, and never silence them
- `@concurrent` goes on implementations, not protocols
- Swift 6 mode is set once, at project level
- A model's `init` only assigns; loading happens in `.task`
- The saved setting is the only owner of the selected category

### Links

- [Roadmap at completion](milestones/v0.3.0-ROADMAP.md)
- [Swift 6 discovery](../docs/discovery/swift6-concurrency/DISCOVERY.md)

---
