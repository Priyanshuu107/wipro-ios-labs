# Lab 3: Compare UIKit and SwiftUI

## Files
- [GreetingSwiftUIView.swift](GreetingSwiftUIView.swift) — Declarative SwiftUI implementation using `@State`.
- [GreetingUIKitViewController.swift](GreetingUIKitViewController.swift) — Imperative UIKit implementation using `UIStackView`, Auto Layout constraints, and `@objc` target-action.
- [ComparisonApp.swift](ComparisonApp.swift) — Extension demonstrating bidirectional interoperability (`UIViewControllerRepresentable` and `UIHostingController`) in a two-tab app.

## Comparison Table

| Dimension | SwiftUI | UIKit |
|-----------|---------|-------|
| **Amount of Code** | ~30 lines for view + state | ~65 lines for view setup, constraints, and action handler |
| **State Updates** | Declarative: mutating `@State` triggers automatic diffing & re-render | Imperative: action handler explicitly mutates `resultLabel.text` |
| **Layout Approach** | Composable stacks (`VStack`), `.padding()`, modifiers | `UIStackView` + explicit `NSLayoutConstraint` anchors |
| **Previews** | Live `#Preview` canvas with instant hot-reload | Requires `UIViewControllerRepresentable` wrapper or simulator rebuild |
| **Interoperability** | Hosts UIKit via `UIViewRepresentable` / `UIViewControllerRepresentable` | Hosts SwiftUI via `UIHostingController` |

## Recommendation
- **Choose SwiftUI** for greenfield iOS 16+ apps, rapid form/list development, shared state across views, and faster UI iteration via `#Preview`.
- **Choose UIKit** when targeting older OS versions, maintaining legacy storyboard/Auto Layout codebases, or needing fine-grained imperative control over complex collection-view layouts, responder chains, or custom transitions.
- **Hybrid**: Embed SwiftUI screens into existing UIKit navigation stacks with `UIHostingController` during incremental migration.
