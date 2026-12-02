# Lab 2D: Error Handling

## Files
- [main.swift](main.swift) — `ValidationError`, throwing `registerStudent`, `do`/`catch` handling, optional vs `Result` comparison, and `Result.mapError` network transformation.

## How to Run
```bash
swift main.swift
```

## Success & Failure Cases

| Case | ID | Name | Mark | Outcome |
|------|----|------|------|---------|
| 1 | `"S101"` | `"Aarav Sharma"` | `91.5` | Success: Registered `S101` |
| 2 | `"S102"` | `"   "` | `85.0` | Failure: `ValidationError.emptyName` |
| 3 | `"S103"` | `"Diya Patel"` | `110.0` | Failure: `ValidationError.invalidMark(110.0)` |
| 4 | `"BAD1"` | `"Rohan Verma"` | `72.0` | Failure: `ValidationError.invalidID("BAD1")` |
| 5 | `"S104"` | `"Meera Nair"` | `-5.0` | Failure: `ValidationError.invalidMark(-5.0)` |
| 6 | `"S105"` | `"Kabir Das"` | `0.0` | Success: Boundary mark `0.0` accepted |

## `throws` vs Optional Return vs `Result`
- **Optional (`T?`)**: Best when there is only one obvious reason a value might be absent (e.g., dictionary lookup or simple parsing) and callers do not need error details.
- **`throws` + `do/catch`**: Best for synchronous/async control flow where failures should propagate upward cleanly and be handled with structured error cases.
- **`Result<Success, Failure>`**: Best when you need to store, transform (`map` / `mapError`), or pass a success/failure outcome as a first-class value (such as completion callbacks or delayed UI state rendering).
