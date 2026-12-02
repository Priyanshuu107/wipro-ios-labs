# Lab 5D: Concurrency Safety

## Files
- [Package.swift](Package.swift) — Swift Package manifest (`Lab5D`).
- [main.swift](Sources/main.swift) — Contrasts `UnsafeCounter` (`@unchecked Sendable` race-prone class) against `SafeCounter` (`actor`), passes `Sendable` `CounterEvent` values across task boundaries, and runs a 5-round concurrent assertion test.

## How to Run
```bash
swift run
```
(In Xcode or with Swift 6 strict concurrency checking enabled via `-strict-concurrency=complete`, removing `@unchecked Sendable` from `UnsafeCounter` produces a compiler diagnostic warning/error about capturing non-Sendable mutable state across concurrent tasks.)

## Beginner Explanation of `Sendable` & Actors
- **`Sendable`**: A marker protocol telling the Swift compiler that a type is safe to pass across concurrent tasks/actors without introducing data races. Immutable value types (`struct CounterEvent` whose properties are `Sendable`) and `actor` types are `Sendable` automatically.
- **Why `SafeCounter` Fixes the Race**: An `actor` serializes access to its mutable state (`value`) through its own mailbox/executor. Only one task executes `increment()` at a time, eliminating lost read-modify-write updates.
- **Compiler Warnings Note**: `UnsafeCounter` explicitly uses `@unchecked Sendable` solely so the before/after comparison compiles side by side; in production code, avoid `@unchecked Sendable` unless guarded by a verified lock (`OSAllocatedUnfairLock` / `NSLock`) and prefer `actor` isolation.
