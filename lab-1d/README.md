# Lab 1D: Optionals and Safe Unwrapping

## Files
- [main.swift](main.swift) — Implements `lookupMarks`, safe `if let`, `guard let`, optional chaining, nil-coalescing, empty text field validation, and `UserProfile`.

## How to Run
```bash
swift main.swift
```

## Optional-Handling Techniques Explained
1. **`if let` (Optional Binding)**: Safely unwraps an optional for a scoped branch (`if` block) and handles the `nil` case in `else` without crashing. Ideal when `nil` is an expected, non-fatal branch.
2. **`guard let` (Early Exit)**: Unwraps an optional and keeps the unwrapped constant in scope for the rest of the function, forcing an early return when the value is `nil` or invalid (such as an empty text field).
3. **Optional Chaining (`?.`)**: Accesses properties or calls methods on an optional (`profile.address?.trimmingCharacters(...).uppercased()`) and propagates `nil` cleanly instead of trapping.
4. **Nil-Coalescing (`??`)**: Supplies a sensible default value when an optional expression evaluates to `nil` (e.g., `"NO ADDRESS"` or default mark `0`).

## Force-Unwrap Audit
Zero force unwraps (`!`) are used anywhere in [main.swift](main.swift). Missing dictionary keys and empty/whitespace text inputs return descriptive messages or defaults safely.
