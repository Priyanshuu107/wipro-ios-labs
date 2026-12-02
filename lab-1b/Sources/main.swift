import Foundation

// Valid setup
do {
    let account = try BankAccount(accountNumber: "ACCT-1001", ownerName: "Priyanshu", initialBalance: 5000.0)
    try account.deposit(amount: 1500.0, note: "Stipend")
    try account.withdraw(amount: 2000.0, note: "Rent")

    SameFileAuditor.flagIfHighValue(account, threshold: 4000.0)
    BranchInspector.printBranchSummary(for: account)

    print("\nTransaction History:")
    for tx in account.transactions {
        print("- \(tx.kind.rawValue): \(tx.amount) (\(tx.note))")
    }

    // Invalid operations safely rejected
    for attempt in [
        ("Zero deposit", { try account.deposit(amount: 0) }),
        ("Negative deposit", { try account.deposit(amount: -100) }),
        ("Overdraft withdrawal", { try account.withdraw(amount: 99999) })
    ] {
        do {
            try attempt.1()
        } catch {
            print("Rejected \(attempt.0): \(error)")
        }
    }
} catch {
    print("Setup failed: \(error)")
}

// Invalid account setups
do {
    _ = try BankAccount(accountNumber: "ACCT-BAD1", ownerName: "   ", initialBalance: 100)
} catch {
    print("Rejected empty owner: \(error)")
}

do {
    _ = try BankAccount(accountNumber: "ACCT-BAD2", ownerName: "Alex", initialBalance: -50)
} catch {
    print("Rejected negative initial balance: \(error)")
}
