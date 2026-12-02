# Lab 2A: Functions and Higher-Order Functions

## Files
- [main.swift](main.swift) — Contains 7+ focused functions (`calculateMean`, `findMaximum`, `isValidEmailLikeInput`, `formatDisplayName`, `totalExpensesUsingHOF`, `totalExpensesUsingLoop`, `sortStudents`, `spendingReportByCategory`).

## How to Run
```bash
swift main.swift
```

## Test Table

| Function | Input | Expected Output |
|----------|-------|-----------------|
| `calculateMean(of:)` | `[78.5, 92.0, 84.0, 96.5, 88.0]` | `87.8` |
| `calculateMean(of:)` | `[]` | `nil` |
| `findMaximum(in:)` | `[78.5, 92.0, 84.0, 96.5, 88.0]` | `96.5` |
| `isValidEmailLikeInput(_:)` | `"priyanshu@wipro.com"` | `true` |
| `isValidEmailLikeInput(_:)` | `"user@.com"` | `false` |
| `formatDisplayName(firstName:lastName:)` | `"  priyanshu "`, `" KUMAR "` | `"Priyanshu Kumar"` |
| `totalExpensesUsingHOF(from:)` | 1 income (`25000`) + 4 expenses (`1450, 250, 800, 1200`) | `3700.0` |
| `sortStudents(_:)` | `Zoya(88), Aarav(95), Kabir(88), Diya(95)` | `Aarav(95), Diya(95), Kabir(88), Zoya(88)` |

## Loop vs. Higher-Order Function Trade-Offs
A `for-in` loop keeps control flow explicit, makes early exits (`break`, `continue`, `return`) straightforward, and avoids creating intermediate arrays on very large datasets. In contrast, chaining `filter`, `map`, and `reduce` states the *intent* declaratively (select expenses, extract amounts, sum them) with immutable data and no mutable accumulator variable in caller scope. For small-to-medium collections where clarity of transformation pipeline matters, higher-order functions are easier to scan; for multi-condition branching, early termination, or hot inner loops, a plain `for` loop (or `.lazy` sequence chaining) can be both clearer and faster.
