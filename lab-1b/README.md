# Lab 1B: Access Control and Encapsulation

## Files
- [Package.swift](Package.swift) — Swift Package manifest (`Lab1B` executable target).
- [BankAccount.swift](Sources/BankAccount.swift) — `BankAccount`, `Transaction`, `BankError`, and `SameFileAuditor`.
- [AccessDemo.swift](Sources/AccessDemo.swift) — `BranchInspector` in a second file demonstrating module-level visibility.
- [main.swift](Sources/main.swift) — Exercises valid/invalid setups, deposits, withdrawals, and read-only transaction history.

## How to Run
```bash
swift run
```

## Access Modifiers Explained
| Modifier | Scope | Usage in This Project |
|----------|-------|-----------------------|
| `private` | Enclosing declaration (and extensions in the same file) | `BankAccount.balance` is `private`, preventing direct writes from `SameFileAuditor`, `BranchInspector`, and `main.swift`. |
| `fileprivate` | Any code in the same `.swift` source file | `BankAccount.auditFlagged` and `formatInternalAuditLine()` are accessible to `SameFileAuditor` in `BankAccount.swift`, but hidden from `AccessDemo.swift`. |
| `internal` | Default access; visible anywhere inside the `Lab1B` module | `BankAccount.branchCode` and `BranchInspector` are shared across files within `Lab1B` without exposing them to external modules. |
| `public` | Visible to external modules that import the target | `BankAccount`, `init`, `currentBalance`, `deposit`, `withdraw`, and `public private(set) var transactions` expose only the safe public API. |

## Extension
`public private(set) var transactions: [Transaction]` allows callers to inspect the transaction log while restricting mutations strictly to `BankAccount`.
