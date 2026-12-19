---
paths:
  - "**/*.swift"
---

# SwiftUI view structure

Lay out SwiftUI views in this order. It comes from the "Structured SwiftUI View" Xcode template.

## Scope

- **New views, and refactors the user asks for:** use this layout.
- **Other edits to existing views:** keep the file's current order. Don't rearrange it or comment on it.
- Reordering must not change behaviour or the arguments callers pass.

## Layout

```swift
@MainActor
struct ExampleView {
    // MARK: Environment
    @Environment(\.dismiss) private var dismiss

    // MARK: Private Properties
    private let spacing: CGFloat = 8

    // MARK: Public Properties
    let title: String

    // MARK: @State
    @State private var isExpanded: Bool

    // MARK: init
    init(title: String, isExpanded: Bool = false) {
        self.title = title
        _isExpanded = State(initialValue: isExpanded)
    }

    // MARK: Computed Properties
    private var displayTitle: String { title.capitalized }

    // MARK: Functions
    private func toggle() { isExpanded.toggle() }
}

// MARK: - View
extension ExampleView: View {
    // MARK: Body
    var body: some View {
        VStack(spacing: spacing) {
            Button(displayTitle, action: toggle)
            if isExpanded { closeButton }
        }
    }

    // MARK: ViewBuilders
    private var closeButton: some View {
        Button("Close") { dismiss() }
    }
}

#Preview {
    ExampleView(title: "example")
}
```

## Where things go

| Section | Contents |
|---|---|
| Environment | `@Environment`, including shared models |
| Private Properties | Private constants and stored values |
| Public Properties | Values the caller passes in, including models, `@Binding` and `@Bindable` |
| @State | State the view owns: `@State`, including models it creates, `@FocusState`, `@AppStorage` |
| init | Only when the automatic memberwise `init` isn't enough |
| Computed Properties | Derived values that aren't views |
| Functions | Actions and helpers that don't return views |
| ViewBuilders | Properties and functions returning `some View` |

- Keep `@MainActor` on the struct. With `: View` in an extension, the struct's own members don't
  reliably get it, and calls to main-actor models then fail to compile.
- Leave out the `MARK` for any section that would be empty.
- Put nested types, such as an `Action` enum, at the top of the struct, before Environment.
- Keep the `View` extension in the same file, so it can use private members.
- Make everything `private` unless callers need it.
- Use `#Preview`, not `PreviewProvider`, and supply any models the view reads from the environment.
- ViewBuilders are for small, static fragments. Anything with its own data, state or computation
  becomes its own `View` struct, as `swiftui-performance.md` explains.
