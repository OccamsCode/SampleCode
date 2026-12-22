---
description: "Occam News — log of completed milestones"
type: Milestones
about: "Occam News"
---

# Milestones

Completed milestone log for this project.

| Milestone | Completed | Duration | Stats |
|-----------|-----------|----------|-------|
| v0.3 Swift 6 Migration | 2026-12-22 | 6 days | 6 phases, 9 plans |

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
