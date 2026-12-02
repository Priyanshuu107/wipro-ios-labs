# Lab 2B: Closures

## Files
- [main.swift](main.swift) — Demonstrates closure sorting (shorthand `$0/$1` and explicit parameter syntax), escaping completion handlers, stateful counter closures, `[weak self]` retain-cycle prevention, and a generic `retry` helper.

## How to Run
```bash
swift main.swift
```

## Key Concepts Covered
- **Trailing Closure & Shorthand Syntax**: `roster.sorted { $0.score > $1.score }` vs explicit `(first: Student, second: Student) -> Bool`.
- **Closure Capture & Lifetime**: `makeCounter` captures `var count` in a heap-allocated box so `count` persists across calls and remains isolated per counter instance.
- **Avoiding Retain Cycles**: `TaskScheduler.onTick` is a stored escaping closure; capturing `[weak self]` prevents `TaskScheduler -> onTick -> TaskScheduler` from keeping `self` alive indefinitely.
- **Extension (`retry`)**: Generic `retry(maxAttempts:operation:)` accepts a throwing closure and retries transient failures cleanly.
