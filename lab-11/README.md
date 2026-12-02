# Lab 11: Measure, Diagnose, Improve (One-Page Report)

## Files
- [PerformanceComparisonView.swift](PerformanceComparisonView.swift) — Repeatable 2,000-record scrolling/filtering workload toggling between uncached (`DateFormatter()` per row + sorting inside `body`) and improved (`static let cachedFormatter` + state-cached filtering).
- [RetainCycleVerification.swift](RetainCycleVerification.swift) — Extension reproducing a strong closure retain cycle (`LeakyProfileSession`) and verifying deallocation after adding `[weak self]` (`FixedProfileSession`).

## Investigation & Diagnosis

### 1. Repeatable Workload
- **Workload**: Render and scroll a 2,000-item `List` of `PerformanceRecord` entries while typing in the search bar.
- **Test Conditions**: Profile in **Release** build configuration (`-O`) on a physical iOS device or iOS Simulator using Xcode Instruments (**Time Profiler** and **Allocations**), keeping dataset size (`count = 2000`) and search interaction identical across baseline and improved runs.

### 2. Baseline Issue Identified
1. **Repeated `DateFormatter` Allocation**: `formatDateUncached(_:)` instantiates a new `DateFormatter` on every visible row render. `DateFormatter` initialization loads ICU locale/calendar tables, creating heavy CPU and heap allocation spikes during fast scrolling.
2. **Repeated Filtering & Sorting During View Evaluation**: `unoptimizedFiltered()` filters and sorts all 2,000 items on every SwiftUI `body` pass instead of only when the search query changes.

### 3. Targeted Improvement
1. Replaced per-row `DateFormatter()` creation with a single lazily initialized `private static let cachedFormatter` in `WorkloadSimulator`.
2. Cached the sorted/filtered result in `@State private var cachedFiltered` updated via `.onAppear` and `.onChange(of: searchText)`.

### 4. Retain Cycle Extension (Instruments Leaks / Allocations)
- `LeakyProfileSession.configureCycle()` captures `self` strongly inside `onComplete`, preventing `deinit` from running (detectable in **Leaks** and **Allocations** as persistent heap growth).
- `FixedProfileSession.configureSafeClosure()` adds `[weak self]`, allowing ARC to release the instance immediately when leaving scope.

> **Verification Note**: Because this workspace was authored on Windows without Xcode/Instruments installed, live Time Profiler / Allocations / Leaks measurements and `.trace` exports must be recorded on macOS in Xcode before submitting quantitative before/after timings.
