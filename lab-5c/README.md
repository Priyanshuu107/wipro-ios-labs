# Lab 5C: Task Groups and Structured Concurrency

## Files
- [Package.swift](Package.swift) — Swift Package manifest (`Lab5C`).
- [main.swift](Sources/main.swift) — Benchmarks sequential vs `withThrowingTaskGroup` vs concurrency-limited task group (`maxConcurrent: 2`), and demonstrates both fail-fast and partial-result failure policies.

## How to Run
```bash
swift run
```

## Timing Analysis (4 × 300 ms Simulated Delays)
- **Sequential**: Runs one `await` after another, so total time is roughly the sum of delays (~1200 ms).
- **Concurrent TaskGroup**: Launches all 4 child tasks concurrently, so total time is bounded by the slowest single child (~300 ms).
- **Concurrency-Limited TaskGroup (`maxConcurrent = 2`)**: Seeds 2 tasks and spawns each subsequent task as a previous one completes, finishing in ~600 ms while capping peak concurrency.

## Cancellation & Task Lifetime
- **Structured Lifetime**: Child tasks created with `group.addTask` cannot outlive the `withTaskGroup` / `withThrowingTaskGroup` scope; the group awaits all children before returning.
- **Fail-Fast vs Partial Results**:
  - In `withThrowingTaskGroup`, if one child throws, the parent receives the error and Swift **automatically cancels remaining child tasks** before rethrowing.
  - In `withTaskGroup(of: Result<CourseDetail, Error>.self)`, each child catches its own error into `.failure`, allowing the caller to return partial successes alongside recorded failures.
