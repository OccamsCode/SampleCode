---
description: "People assessing my work can see how I design, build and test a modern SwiftUI app, using Apple's own frameworks."
type: Project
about: "Occam News"
---

# Occam News

## What This Is

Occam News is a SwiftUI news app for iPhone and iPad. People can browse headlines by category, search for articles and save bookmarks, with stories from the GNews API.

The code, target, scheme and app currently spell the name "Occcam News". Correcting that is planned work.

## Core Value

People assessing my work can see how I design, build and test a modern SwiftUI app, using Apple's own frameworks.

Clear, well-explained code comes before extra features.

## Current State

| Attribute | Value |
|-----------|-------|
| Type | Application |
| Version | 0.3.0 (the Xcode project still says 1.0) |
| Status | Working app, in active development |
| Last Updated | 2026-12-23 |

## Requirements

### Core Features

- Browse headlines by category
- Search for articles, with recent searches
- Save bookmarks
- Read and share articles
- Sidebar layout on iPad and in landscape

### Validated (Shipped)

Phases 1 to 6 are the v0.3 Swift 6 Migration. Phase 7 onwards is the v0.4 Warning-Free Build.

- [x] All core features above
- [x] Older responses no longer replace newer ones, and saved bookmarks are no longer lost (PR 45)
- [x] Full concurrency checking on, and UI models fully on the main actor — Phase 1 (PR 46)
- [x] Article dates correct in every region, and saved search history no longer lost — Phase 1 (PR 47)
- [x] Dependencies passed through initialisers; Injection and Swifter removed; no concurrency warnings — Phase 2 (PR 48)
- [x] Decoding kept off the main thread with `@concurrent` and a test; Approachable Concurrency on — Phase 3 (PR 49)
- [x] Swift 6 mode for all three targets, with no concurrency warnings — Phase 4 (PR 50)
- [x] Poppify's value types are `Sendable` in 1.2.0; `NewsClient` stores its environment, and the app has its own response errors — Phase 5 (PR 51)
- [x] UI models use `@Observable`, and article previews work again — Phase 6 (PR 52)
- [x] Quick category changes and refreshes stay within GNews's limit of one request per second — Phase 6 (PR 53)
- [x] No Swift or SwiftLint warnings in Debug and Release builds — Phase 7 (PR 56)
- [x] Swift warnings fail the build, and CI must pass before a pull request can merge — Phase 8 (PR 57)

### Active (In Progress)

**v0.4 Warning-Free Build**
- [x] No Swift or SwiftLint warnings in Debug and Release builds (phase 7)
- [x] Swift warnings fail the build (phase 8)
- [x] CI's build workflow back on, with Xcode 26 or later (phase 8)

### Planned (Next)

- [ ] Correct the spelling from "Occcam News" to "Occam News". This covers the app name, target, scheme, folder, module and file headers. Decide on the bundle ID separately: changing it makes iOS treat the app as new, so existing installs would lose their bookmarks.
- [ ] Stop very wide article images pushing a row's text off the screen
- [ ] Update the README's "No 3rd Frameworks" section to match the rule below
- [ ] Report read errors from `PlistStore` instead of hiding them, so an unreadable file isn't overwritten
- [ ] From the README: Dark Mode, Dynamic Type, VoiceOver, UI tests, localisation, image caching, removing magic strings and numbers, and wider iPad, macOS and tvOS support

### Out of Scope

- The old UIKit version, which stays on its own branch

## Target Users

**Primary:** people assessing the author's work, such as employers and interviewers
- They read the code, tests and pull requests as much as they use the app

**Secondary:** people reading news in the app

## Constraints

### Technical Constraints

- Supports iOS 17 and later; needs Xcode 26 or later, because `@concurrent` is a Swift 6.2 feature
- Third-party frameworks need a written justification, and mustn't conflict with the project's purpose of showing knowledge of Apple's own frameworks. The author's own packages are fine.
- The API key stays out of git, in `Secrets.xcconfig`
- New and refactored views follow the rules in `.claude/rules/`

### Business Constraints

- Every change to `main` goes through a pull request. Squash is the only merge method allowed on GitHub.
- No deadline

## Key Decisions

| Decision | Rationale | Date | Status |
|----------|-----------|------|--------|
| Code is nonisolated by default, with `@MainActor` only on UI models | Keeps non-UI work off the main actor, and makes isolation visible | 2026-12-16 | Active since phase 1: UI models are `@MainActor` as whole types |
| Replace Injection with initialiser injection | Injection relies on mutable global state, which Swift 6 rejects | 2026-12-16 | Done in phase 2 |
| Remove Swifter | No code uses it | 2026-12-16 | Done in phase 2 |
| Third-party frameworks allowed with justification | Replaces the README's outright ban | 2026-12-16 | Active |
| Store `Sendable` values and build Poppify types on demand | Avoids `@preconcurrency`, so the compiler checks everything | 2026-12-17 | Replaced in phase 5: Poppify's value types are `Sendable`, so they are stored |
| Mark the repository's methods `@concurrent`, not the protocols | Decoding stays in the background whatever the settings; doubles choose for themselves | 2026-12-17 | Active |
| Set Swift 6 mode once, at project level | Targets can't drift apart, and new ones inherit it | 2026-12-18 | Active |
| Read API dates as ISO 8601 | A `DateFormatter` used the device's calendar, so dates were wrong in some regions | 2026-12-17 | Active |
| The app owns its status code and decoding errors, in `NewsError` | The app makes those checks, and Poppify 1.1.1 removed those errors | 2026-12-18 | Active |
| Space requests for GNews's Free plan, one per second | Faster requests are answered with a 429 error | 2026-12-19 | Active; revisit on a paid plan |
| A UI model's `init` only assigns; loading is called from `.task` | `@State` can recreate models, which would read files again | 2026-12-19 | Active |
| The saved setting is the only owner of the selected category | Two owners meant two requests for one change | 2026-12-19 | Active |
| SwiftLint's warnings fail CI, not builds in Xcode | Style problems shouldn't stop the app running | 2026-12-22 | Active |
| CI runs on GitHub's Intel Macs | Apple silicon ones were too often unavailable | 2026-12-23 | Active; revisit when GitHub has more |

Full reasoning: [Swift 6 discovery](../docs/discovery/swift6-concurrency/DISCOVERY.md)

## Success Metrics

| Metric | Target | Current | Status |
|--------|--------|---------|--------|
| Swift 6 mode | All three targets, no concurrency warnings | All three targets in Swift 6 mode; no concurrency warnings | Achieved |
| Unit tests | All passing | 47 of 47 | Achieved |
| Code coverage | Over 65% | Not measured recently | Unknown |
| Non-UI work off the main actor | Decoding and file access, protected by a test | Decoding tested; file access kept off by the `PlistStore` actor, without a test | On track |
| CI | Build and tests pass on every PR | Required on `main`; two passes in a row | Achieved |
| Build warnings | None from Swift or SwiftLint | None, and CI rejects new ones | Achieved |

## Tech Stack / Tools

| Layer | Technology | Notes |
|-------|------------|-------|
| UI | SwiftUI | iOS 17+ |
| Language | Swift 6 mode, Approachable Concurrency | Nonisolated by default |
| Networking | Poppify 1.2.0 | The author's package |
| Dependencies | Initialisers | Created once in `OCNApp` |
| Storage | Plist files | Bookmarks and search history |
| News source | GNews API | Needs an API key |
| Tests | XCTest | 47 unit tests, no UI tests yet |
| CI | GitHub Actions | Intel Mac, Xcode 26.2, SwiftLint 0.65.1 |

## Specialized Flows

See: .paul/SPECIAL-FLOWS.md

Quick Reference:
- /swift-code-review → Swift code changes
- /mattpocock-skills:tdd → Bug fixes and behaviour changes

## Links

| Resource | URL |
|----------|-----|
| Repository | https://github.com/OccamsCode/SampleCode |

---
*PROJECT.md — Updated when requirements or context change*
*Last updated: 2026-12-23 after Phase 8*
