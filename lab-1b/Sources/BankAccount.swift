import Foundation

public struct Transaction {
    public enum Kind: String {
        case opening = "OPENING"
        case deposit = "DEPOSIT"
        case withdrawal = "WITHDRAWAL"
    }

    public let kind: Kind
    public let amount: Double
    public let timestamp: Date
    public let note: String
}

public enum BankError: Error, CustomStringConvertible {
    case invalidOwnerName
    case negativeInitialBalance
    case invalidAmount
    case insufficientFunds(available: Double, requested: Double)

    public var description: String {
        switch self {
        case .invalidOwnerName:
            return "Owner name must not be empty."
        case .negativeInitialBalance:
            return "Initial balance cannot be negative."
        case .invalidAmount:
            return "Amount must be greater than zero."
        case .insufficientFunds(let available, let requested):
            return "Insufficient funds: available \(available), requested \(requested)."
        }
    }
}

public final class BankAccount {
    public let accountNumber: String
    public let ownerName: String

    // Stored privately so external callers cannot assign balance directly.
    private var balance: Double

    // Extension: Read-only externally via `private(set)`.
    public private(set) var transactions: [Transaction] = []

    // Visible within this file only.
    fileprivate var auditFlagged: Bool = false

    // Visible within the same module only.
    internal var branchCode: String

    public init(accountNumber: String, ownerName: String, initialBalance: Double, branchCode: String = "BLR-01") throws {
        let trimmedOwner = ownerName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedOwner.isEmpty else {
            throw BankError.invalidOwnerName
        }
        guard initialBalance >= 0 else {
            throw BankError.negativeInitialBalance
        }

        self.accountNumber = accountNumber
        self.ownerName = trimmedOwner
        self.balance = initialBalance
        self.branchCode = branchCode

        if initialBalance > 0 {
            self.transactions.append(
                Transaction(kind: .opening, amount: initialBalance, timestamp: Date(), note: "Opening balance")
            )
        }
    }

    public var currentBalance: Double {
        balance
    }

    public func deposit(amount: Double, note: String = "Deposit") throws {
        guard amount > 0 else {
            throw BankError.invalidAmount
        }
        balance += amount
        transactions.append(Transaction(kind: .deposit, amount: amount, timestamp: Date(), note: note))
    }

    public func withdraw(amount: Double, note: String = "Withdrawal") throws {
        guard amount > 0 else {
            throw BankError.invalidAmount
        }
        guard amount <= balance else {
            throw BankError.insufficientFunds(available: balance, requested: amount)
        }
        balance -= amount
        transactions.append(Transaction(kind: .withdrawal, amount: amount, timestamp: Date(), note: note))
    }

    fileprivate func formatInternalAuditLine() -> String {
        "[\(branchCode)] \(accountNumber) (\(ownerName)) -> Balance: \(balance), Flagged: \(auditFlagged)"
    }
}

/// Same-file helper can access `fileprivate` members of `BankAccount`, but NOT `private var balance`.
public enum SameFileAuditor {
    public static func flagIfHighValue(_ account: BankAccount, threshold: Double) {
        if account.currentBalance >= threshold {
            account.auditFlagged = true
        }
        print("Same-file audit: \(account.formatInternalAuditLine())")
    }
}
