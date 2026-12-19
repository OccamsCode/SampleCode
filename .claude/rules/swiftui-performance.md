---
paths:
  - "**/*.swift"
---

# SwiftUI performance

Apply these when creating or refactoring SwiftUI views. The app targets iOS 17.
Based on "The SwiftUI Mindset" by Natalia Panferova: https://www.youtube.com/watch?v=Y_Ov-ddMb24

## Scope

- **New views, and refactors the user asks for:** follow every rule.
- **Other edits to existing views:** don't add new violations. Mention existing ones briefly in your
  reply and leave them alone.
- Refactors must not change behaviour, appearance or accessibility.

## 1. Split views into structs

- Give each view one job. Move a section into its own `View` struct when it has its own data,
  state or computation.
- A computed property or method returning `some View` still runs with the parent's `body`. Use one
  only for small, static fragments.
- Don't hesitate to add a view struct for performance reasons: they are lightweight values.

## 2. Depend only on what the view shows

- Pass the values a view displays, not the whole model: `IngredientList(ingredients: recipe.ingredients)`,
  not `IngredientList(recipe: recipe)`. A row that shows most of an `Article` can take the `Article`.
- Use `@Observable` for models, not `ObservableObject`. A view then updates only for the properties it
  reads, not for every change to the model.
- Own the model with `@State private var`, pass it as a plain property, and use `@Bindable` only
  where bindings are needed. Share it widely with `.environment(model)`.
- Models shown by `AsyncContentView` are `@Observable` and conform to `LoadableObject`.
- Mark `@AppStorage` inside an `@Observable` model as `@ObservationIgnored`. Views aren't updated when
  it changes, so a view that shows the value needs its own `@AppStorage`.

## 3. Make views easy to compare

- Avoid storing closures in child views, above all in list rows. SwiftUI often can't tell whether a
  closure that captures values has changed, so the child's `body` can run whenever the parent's does.
- Instead, put the action on an `@Observable` model the child reads from the environment, or handle
  it in the parent.
- For view content, call the `@ViewBuilder` closure in `init` and store the result, as
  `AdaptiveLayoutContentView` does.
- Closures passed to SwiftUI's own views, such as `Button`, are fine.
- If closures can't be avoided and profiling shows a cost, use `Equatable` with `.equatable()`.
  Compare every input that affects the view, or it will show stale data.

## 4. Keep initialisers and `body` cheap

- `init` and property defaults only assign values. They run every time the parent updates, so no
  networking, file access, formatters or expensive models.
- Load data with `.task`, or `.task(id:)` when it depends on an input. It can run again when the view
  reappears, so skip the load if the data is already there.
- `@State` can build a new model each time the parent updates, and discard it. So a model's `init` must
  not start tasks or read files. Put that in a function the view calls from `.task`, and make it safe to
  repeat, as `SearchObservable.loadSearchHistory()` does.
- Don't sort, filter or decode in `body`. Do it when the data changes.
- Don't create formatters in `body` or for each view. In new text, use `Text(date, format:)` or
  `.formatted()`. When refactoring, keep the existing formatter and share it as a
  `private static let`, as `ArticleRowView` does, unless you've checked the output is identical.
  For example, `RelativeDateTimeFormatter` shows 2 h 50 min as "2 hours ago", but the `.relative`
  format style rounds it to "3 hours ago".

## 5. Keep identity stable

- Use `if/else` or `switch` only to show a different view. To change how one view looks, put the
  condition inside the modifier:

  ```swift
  // Avoid: switching branches resets state and runs .task again
  if isHighlighted { content.background(.yellow) } else { content }

  // Prefer: one view with stable identity
  content.background(isHighlighted ? Color.yellow : Color.clear)
  ```

- Don't write modifiers that wrap their content in only one branch of a condition.
- `ForEach` and `List` IDs must be unique, stable and cheap. Never use indices or a `UUID()` made
  during rendering. `\.self` is fine for unique, unchanging values.
- Placeholder rows need different IDs too: `Array(repeating: .preview(), count: 4)` repeats one ID.

## Before you finish

- Check each changed view against sections 1 to 5.
- Don't claim something is faster without measuring it. To see why a view updates, add
  `let _ = Self._printChanges()` to `body` temporarily, then remove it. For real cost, profile a
  Release build with the SwiftUI template in Instruments.
- Don't add `LazyVStack`, `drawingGroup()` or `.equatable()` without evidence that they help.
