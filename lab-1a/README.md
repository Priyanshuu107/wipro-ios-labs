# Lab 1A: Swift Basics, Variables, Types, and Operators

## Files
- [main.swift](main.swift) — Command-line Swift program demonstrating variables/constants, operators, `if/else` & `switch` grading, boundary validation, and the refactored `evaluateStudent` function.

## How to Run
```bash
swift main.swift
```

## Why Each Variable Is `let` or `var`
- `let expectedSubjects = 5`, `let maxTotal = 500.0`, `let passingMark = 40.0`, `let minimumAttendance = 75.0`: Immutable configuration constants that never change during evaluation.
- `let name`, `let rollNumber`, `let marks`, `let attendancePercentage` inside `StudentReport`: Snapshot values for a single evaluation run.
- `var total = 0.0` in `evaluateStudent`: Accumulator mutated inside the `for` loop via `+=`.
- `var bonusPoints = 10` in `demonstrateOperators`: Mutated sequentially to demonstrate `+=`, `-=`, and `*=`.
- `let average`, `let percentage`, `let passed`, `let gradeIfElse`, `let gradeSwitch`: Computed once per evaluation and never reassigned, preventing accidental mutation.

## Test Table (9 Input/Output Cases)

| # | Student | Marks | Attendance | Expected Outcome |
|---|---------|-------|------------|------------------|
| 1 | Aarav Sharma | `[95, 92, 88, 91, 94]` | `92.0%` | Total `460.0`, Avg `92.00`, `92.00%`, `PASS`, Grade `A+` |
| 2 | Diya Patel (Boundary 100) | `[100, 100, 100, 100, 100]` | `100.0%` | Total `500.0`, Avg `100.00`, `100.00%`, `PASS`, Grade `A+` |
| 3 | Rohan Verma (Pass boundary) | `[40, 40, 40, 40, 40]` | `75.0%` | Total `200.0`, Avg `40.00`, `40.00%`, `PASS`, Grade `D` |
| 4 | Sneha Nair (Failing subject mark) | `[85, 80, 35, 78, 82]` | `90.0%` | Total `360.0`, Avg `72.00`, `72.00%`, `FAIL`, Grade `F` |
| 5 | Kiran Rao (Boundary 0) | `[0, 0, 0, 0, 0]` | `80.0%` | Total `0.0`, Avg `0.00`, `0.00%`, `FAIL`, Grade `F` |
| 6 | Meera Iyer (Low attendance) | `[82, 84, 79, 88, 81]` | `65.0%` | Total `414.0`, Avg `82.80`, `82.80%`, `FAIL`, Grade `F` |
| 7 | Vikram Das (Mark > 100) | `[75, 105, 80, 70, 65]` | `85.0%` | Validation error: Subject #2 mark must be `0...100` |
| 8 | Ananya Sen (Negative attendance) | `[75, 82, 80, 70, 65]` | `-5.0%` | Validation error: Attendance must be `0...100` |
| 9 | Kabir Mehta (Negative mark) | `[-1, 70, 75, 80, 85]` | `88.0%` | Validation error: Subject #1 mark must be `0...100` |
