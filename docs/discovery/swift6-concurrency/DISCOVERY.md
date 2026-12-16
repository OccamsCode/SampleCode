---
phase: v0.3 milestone, phases 1 to 6
topic: Swift 6 and Swift concurrency migration
depth: deep
confidence: HIGH
created: 2026-12-16
---

# Discovery: Swift 6 and Swift concurrency

> **Update, 2026-12-16:** the two bugs described below are fixed in PR 45, so step 1 is done apart from
> the shared date parser. The remaining steps are in [the roadmap](../../../.paul/ROADMAP.md).

**Recommendation:** Move to Swift 6 mode with code **nonisolated by default**. Put `@MainActor` only on
UI models, mark network and decoding work `@concurrent`, and keep one actor for file storage.

**Confidence:** HIGH. A throwaway prototype of this design built in Swift 6 mode with no concurrency
warnings and passed all 23 existing tests. Confidence is MEDIUM on the package changes, which were
not prototyped.

## Objective

- What is wrong with the concurrency code today?
- Where should each kind of work run, and how do we avoid using the main actor needlessly?
- Which build settings should we use, and what do they change at runtime?
- What order keeps each step small and safe?

## Scope

**Include:** the app, its tests, how it uses Poppify and Injection, Apple's guidance, and leading
community voices.

**Exclude:** redesigning screens, and replacing Combine in `Pixel`, which no screen uses yet.

## Where the app stands

The early attempt is sound in outline: async networking, an actor for storage and `@MainActor` on two
models. It is unfinished, and parts of it work around the compiler. With full checking on, the
compiler reports **nine** concurrency problems:

| Problem | Where | Cause |
|---|---|---|
| 4 unsafe global variables | `InjectedValues+Extension.swift` | Injection keeps dependencies in mutable statics |
| 2 invalid `nonisolated` properties | `SearchObservable`, `ArticleListViewObservable` | `LoadableObject` requires a `nonisolated` `phase`, which turns off protection for UI state |
| 2 unsafe uses of `repository` | Same two models | The repository isn't `Sendable` |
| 1 unsafe `Task` | `ArticleListViewObservable.load()` | Only one method of the class is on the main actor |

### Bugs the compiler can't find

I reproduced both of these in the current code:

1. **An old response can replace a newer one.** `load()` starts a `Task` that nothing cancels, so the
   `Task.isCancelled` checks never take effect. With a slow first request, the app had Sports selected
   but showed General. Clearing a search has the same flaw by reading the code, but I didn't test it.
2. **Saved bookmarks can be lost.** If a bookmark is added before the saved ones finish loading, the
   file is overwritten with only the new one. In the test, two saved bookmarks were erased. The window
   is short, right after launch, so it should be rare, but the loss is permanent.

### Where work runs

| Work | Today | With Approachable Concurrency on and no other change |
|---|---|---|
| Waiting for the network | Doesn't block the main thread | Same |
| Decoding and mapping articles | Background | **Main thread** |
| Reading and writing files | Background (actor) | Background (actor) |

The second column is the main trap. The setting changes where existing code runs, and the compiler
gives no warning. I confirmed it with a test.

**Timing** (simulator, debug build, so treat as relative): for 10 articles, decoding took about 0.3 ms
and mapping about 3 ms. Mapping is slower because `DomainMapper` creates a `DateFormatter` for every
article. Fixing that matters more than which thread it uses.

## Findings

### Option A: MainActor by default

**Sources:** Apple ([WWDC25 268](https://developer.apple.com/videos/play/wwdc2025/268/)),
[Paul Hudson](https://www.hackingwithswift.com/articles/277/whats-new-in-swift-6-2),
[Donny Wals](https://www.donnywals.com/should-you-opt-in-to-swift-6-2s-main-actor-isolation/) and
[Antoine van der Lee](https://www.avanderlee.com/concurrency/default-actor-isolation-in-swift-6-2/)
favour it for app targets.

**Pros:**
- Fewer annotations in UI code, and fewer early errors.
- Apple's recommendation for app modules, and the default for new Xcode 26 projects.

**Cons:**
- It is what you asked to avoid: models, mappers and networking go on the main actor until marked otherwise.
- It didn't build as the app stands: `Article`'s decoding became main-actor-only, so `PlistStore`
  couldn't use it. Marking the models `nonisolated` should fix that, but I didn't test it.
- It hides where work runs, which makes it harder to learn.

**For our use case:** poor fit.

### Option B: Nonisolated by default, isolate on purpose

**Sources:** [Matt Massicotte](https://www.massicotte.org/blog/mainactor-by-default/) advises against a
MainActor default. [Point-Free](https://www.pointfree.co/episodes/ep369-isolation-mainactor-default)
doubt its value (introduction only; the episode is paywalled).

**Pros:**
- Every `@MainActor` is a visible decision.
- Models and networking work from any actor with few annotations.
- Proven here by the prototype.

**Cons:**
- UI models need an explicit `@MainActor`. This app has only three.
- It differs from Apple's suggested app default, so it should be written down.

**For our use case:** strong fit.

### Option C: Swift 6 mode with the fewest edits

Silence the errors with `nonisolated(unsafe)` and `@unchecked Sendable`.

**Pros:** quickest.

**Cons:** keeps both bugs and the unsafe globals, and only looks finished.

**For our use case:** reject.

## Comparison

| Criteria | A: MainActor default | B: Nonisolated default | C: Silence errors |
|---|---|---|---|
| Keeps non-UI work off main | Only where marked | Yes | Unchanged |
| Builds in Swift 6 mode | Not as it stands | Yes, once the nine problems are fixed | Likely, not tested |
| Fixes the two bugs | Separate work | Separate work | No |
| Annotations needed | On non-UI code | On three UI models | Unsafe ones |
| Teaches the system | Hides it | Makes it visible | No |

## Recommendation

**Choose: Option B**

**Rationale:** it matches your goal, the app has only three UI models to annotate, and the prototype works.

### Where each part should run

| Part | Isolation | Why |
|---|---|---|
| `Article`, `Source`, `RemoteHeadlines`, requests, `DomainMapper` | None; plain `Sendable` values | Usable anywhere |
| `NewsClient`, `NewsRepository` | `Sendable` structs | No changing state, so no actor needed |
| Repository fetch, decode and map | `@concurrent` | Always in the background, whatever the build settings |
| `PlistStore` | `actor` | Keeps reads and writes of a file in order |
| The three observable models | `@MainActor` on the whole class | They hold UI state |
| `LoadableObject` | `@MainActor` protocol | Removes the `nonisolated` workaround |
| Views | Already `@MainActor` | From SwiftUI's `View` protocol |

At today's payload size, `@concurrent` mainly makes behaviour predictable. It won't be a visible speed-up.

### Build settings, for all three targets

| Setting | Value |
|---|---|
| Swift Language Version | 6 |
| Default Actor Isolation | nonisolated |
| Approachable Concurrency | Yes, but only **after** `@concurrent` is in place |

### Other decisions

- **Dependencies:** pass them through initialisers and remove the Injection package. It has two users
  in the app, and its design relies on mutable global state. Tests also get simpler, as they stop
  changing shared state.
- **Poppify:** you own it, so add `Sendable` to its types there. Until then, `@preconcurrency import`
  works, but it hides real warnings as well as false ones.
- **`@Observable`:** worth doing, as a separate step after Swift 6. It isn't needed for Swift 6, and it
  affects `AsyncContentView`, all three models and `@AppStorage`.
- **Avoid:** `Task.detached`, scattered `MainActor.run`, `@unchecked Sendable` and `nonisolated(unsafe)`.

### Suggested order, one PR each

1. **Fix the two bugs** with tests, still in Swift 5. Share one date parser in `DomainMapper`.
2. **Turn on full checking** as warnings, and put `@MainActor` on the models and `LoadableObject`.
3. **Replace Injection** with initialisers, and make the client and repository `Sendable` structs.
4. **Add `@concurrent`**, with a test that decoding stays off the main thread, then turn on Approachable Concurrency.
5. **Switch to Swift 6 mode.**
6. **Follow-ups:** `Sendable` in Poppify, then `@Observable`.

**Caveats:**
- Swift 6 mode adds runtime checks that can crash if a callback arrives on the wrong thread. Try every screen, not just the tests.
- CI is off this week, so each step relies on local builds and tests.
- Xcode 27 changes how `@State` creates its first value, which matters for step 6.

## Open Questions

- Remove the Injection package, or update it for Swift 6? — Impact: medium. Recommended: remove.
- Update Poppify before or after the app? — Impact: low. Recommended: after, so the app isn't blocked.
- Include `@Observable` in this work? — Impact: medium. Recommended: yes, as the last step.

## Quality Report

**Sources consulted** (2026-12-16):
- Apple: [Embracing Swift concurrency](https://developer.apple.com/videos/play/wwdc2025/268/) (2025), [Migrate your app to Swift 6](https://developer.apple.com/videos/play/wwdc2024/10169/) (2024), [Adopting Swift 6](https://developer.apple.com/documentation/swift/adoptingswift6) (undated), [Build settings](https://developer.apple.com/documentation/xcode/build-settings-reference) (undated), [WWDC26 session 269](https://developer.apple.com/videos/play/wwdc2026/269/) (2026)
- Swift Evolution: [SE-0461](https://github.com/swiftlang/swift-evolution/blob/main/proposals/0461-async-function-isolation.md), [SE-0466](https://github.com/swiftlang/swift-evolution/blob/main/proposals/0466-control-default-actor-isolation.md), [SE-0470](https://github.com/swiftlang/swift-evolution/blob/main/proposals/0470-isolated-conformances.md), [SE-0423](https://github.com/swiftlang/swift-evolution/blob/main/proposals/0423-dynamic-actor-isolation.md)
- Paul Hudson: [What's new in Swift 6.2](https://www.hackingwithswift.com/articles/277/whats-new-in-swift-6-2) (2025), [Don't use an actor for SwiftUI models](https://www.hackingwithswift.com/quick-start/concurrency/important-do-not-use-an-actor-for-your-swiftui-data-models) (2024)
- Matt Massicotte: [MainActor by default](https://www.massicotte.org/blog/mainactor-by-default/) (Nov 2025), [When to use an actor](https://www.massicotte.org/actors/) (updated May 2026), [Stateless actors](https://www.massicotte.org/stateless-actors/) (May 2026), [Problematic patterns](https://www.massicotte.org/problematic-patterns/) (updated Apr 2026)
- Donny Wals: [Main actor isolation](https://www.donnywals.com/should-you-opt-in-to-swift-6-2s-main-actor-isolation/) (Sep 2025), [@concurrent](https://www.donnywals.com/what-is-concurrent-in-swift-6-2/) (updated Jul 2025)
- Antoine van der Lee: [Approachable Concurrency](https://www.avanderlee.com/concurrency/approachable-concurrency-in-swift-6-2-a-clear-guide/) (Nov 2025), [Default isolation](https://www.avanderlee.com/concurrency/default-actor-isolation-in-swift-6-2/) (updated Aug 2026)

**Verification:**
- Nine compiler problems, and Option A failing to build: full-checking builds with Xcode 26.1.
- Decoding moving to the main thread: ran the same test with the setting off and on; matches SE-0461 and Hudson.
- Both bugs, and their fixes: reproduced in the current code, then fixed in the prototype.
- Option B works: prototype in Swift 6 mode, 23 existing tests and 4 probes passed.

**Where the experts disagree:** Apple, Hudson, Wals and van der Lee favour MainActor by default for
apps. Massicotte and Point-Free don't. Both sides accept `@MainActor` UI models and using `@concurrent`
sparingly, so the choice here is mostly about the default.

**Assumptions (not verified):**
- Adding `Sendable` to Poppify is straightforward.
- The prototype behaves correctly on every screen. Only the tests were run, with a dummy API key.
- Timings on a real device. They were measured in the simulator only.

---
*Discovery completed: 2026-12-16*
*Confidence: HIGH*
*Ready for: /paul:plan*
