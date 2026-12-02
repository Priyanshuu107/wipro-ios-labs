# Lab 10A: XCTest Unit Tests

## Files
- [Package.swift](Package.swift) — Swift Package defining `Lab10ACore` and `Lab10ACoreTests`.
- [CoreLogic.swift](Sources/Lab10ACore/CoreLogic.swift) — `GradeCalculator`, `FormValidator`, `StudyTaskViewModel`, and `CourseDirectoryLoader` (with `CourseDirectoryServicing` protocol).
- [Lab10ACoreTests.swift](Tests/Lab10ACoreTests/Lab10ACoreTests.swift) — 10 deterministic unit tests covering normal cases, boundary cases, invalid input, view-model operations, and mocked async loading.

## How to Run
```bash
swift test
```
(Or run via `Cmd + U` in Xcode.)
