import Foundation

/// Separate file in the same module (`Lab1B`):
/// - Can access `public` and `internal` members (e.g., `branchCode`, `currentBalance`, `transactions`).
/// - Cannot access `fileprivate` (`auditFlagged`, `formatInternalAuditLine()`) or `private` (`balance`).
internal struct BranchInspector {
    internal static func printBranchSummary(for account: BankAccount) {
        print("Branch Inspector -> Account: \(account.accountNumber), Branch: \(account.branchCode), Balance: \(account.currentBalance)")
        print("Transactions count (read-only externally): \(account.transactions.count)")
    }
}
