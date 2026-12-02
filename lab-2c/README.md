# Lab 2C: Protocols, Extensions, and Generics

## Files
- [Package.swift](Package.swift) — Swift Package manifest (`Lab2C`).
- [main.swift](Sources/main.swift) — `Displayable` protocol, `Student` & `Course` conformances, `String.truncated(to:)`, generic `Stack<T>` conforming to `InspectableContainer`, constrained `printAllSummaries`, and 8+ `assert` checks.

## How to Run
```bash
swift run
```

## Protocol Constraint Example
- **Valid**: `printAllSummaries(for: students)` and `printAllSummaries(for: courses)` compile because both `Student` and `Course` conform to `Displayable`.
- **Invalid**: `printAllSummaries(for: [1, 2, 3])` produces a compile-time error (`Global function 'printAllSummaries(for:)' requires that 'Int' conform to 'Displayable'`).

## Why an Extension Cannot Replace a New Type for Stored State
Swift extensions can add computed properties, methods, initializers, subscripts, and protocol conformances, **but cannot add stored instance properties** (memory layout of an existing type cannot be altered from an extension). Whenever you need independent per-instance stored state (like `private var storage: [T]` in `Stack<T>`), you must define a new `struct`, `class`, or `actor` instead of an extension.
