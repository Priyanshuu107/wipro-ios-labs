import Foundation

// MARK: - Models

struct Transaction {
    enum Kind {
        case income
        case expense
    }

    let title: String
    let category: String
    let amount: Double
    let kind: Kind
}

struct Student {
    let name: String
    let marks: Int
}

// MARK: - Reusable Functions (5+ functions with clear parameter labels & return types)

/// 1. Calculate arithmetic mean of numeric values.
func calculateMean(of values: [Double]) -> Double? {
    guard !values.isEmpty else { return nil }
    let sum = values.reduce(0.0, +)
    return sum / Double(values.count)
}

/// 2. Find maximum value in an array.
func findMaximum(in values: [Double]) -> Double? {
    guard var currentMax = values.first else { return nil }
    for value in values.dropFirst() where value > currentMax {
        currentMax = value
    }
    return currentMax
}

/// 3. Validate an email-like string (basic structural check without regex fragility).
func isValidEmailLikeInput(_ rawEmail: String) -> Bool {
    let trimmed = rawEmail.trimmingCharacters(in: .whitespacesAndNewlines)
    let parts = trimmed.split(separator: "@", omittingEmptySubsequences: false)
    guard parts.count == 2 else { return false }
    let localPart = parts[0]
    let domainPart = parts[1]
    guard !localPart.isEmpty, domainPart.contains("."), !domainPart.hasPrefix("."), !domainPart.hasSuffix(".") else {
        return false
    }
    return !trimmed.contains(" ")
}

/// 4. Format a display name (trims extra whitespace and capitalizes each word).
func formatDisplayName(firstName: String, lastName: String) -> String {
    let cleanFirst = firstName.trimmingCharacters(in: .whitespacesAndNewlines)
    let cleanLast = lastName.trimmingCharacters(in: .whitespacesAndNewlines)
    return [cleanFirst, cleanLast]
        .filter { !$0.isEmpty }
        .map { $0.capitalized }
        .joined(separator: " ")
}

/// 5. Higher-order function pipeline: filter expenses, map to amounts, reduce to total.
func totalExpensesUsingHOF(from transactions: [Transaction]) -> Double {
    transactions
        .filter { $0.kind == .expense }
        .map { $0.amount }
        .reduce(0.0, +)
}

/// 6. Equivalent loop-based implementation for comparison.
func totalExpensesUsingLoop(from transactions: [Transaction]) -> Double {
    var total = 0.0
    for transaction in transactions {
        if transaction.kind == .expense {
            total += transaction.amount
        }
    }
    return total
}

/// 7. Sort students by marks descending, breaking ties alphabetically by name.
func sortStudents(_ students: [Student]) -> [Student] {
    students.sorted { lhs, rhs in
        if lhs.marks != rhs.marks {
            return lhs.marks > rhs.marks
        }
        return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
    }
}

/// Extension: Compose filter/map/reduce into total spending grouped by category.
func spendingReportByCategory(from transactions: [Transaction]) -> [String: Double] {
    transactions
        .filter { $0.kind == .expense }
        .map { ($0.category, $0.amount) }
        .reduce(into: [String: Double]()) { report, item in
            report[item.0, default: 0.0] += item.1
        }
}

// MARK: - Demo Execution

let scores = [78.5, 92.0, 84.0, 96.5, 88.0]
print("Mean score: \(calculateMean(of: scores) ?? 0.0)")
print("Max score: \(findMaximum(in: scores) ?? 0.0)")
print("Empty mean: \(String(describing: calculateMean(of: [])))")

for email in ["priyanshu@wipro.com", "invalid-email", "user@.com", "  alex.dev@ios.org  "] {
    print("Email '\(email)' valid? \(isValidEmailLikeInput(email))")
}

print("Formatted name: '\(formatDisplayName(firstName: "  priyanshu ", lastName: " KUMAR "))'")

let transactions: [Transaction] = [
    Transaction(title: "Stipend", category: "Income", amount: 25000, kind: .income),
    Transaction(title: "Groceries", category: "Food", amount: 1450, kind: .expense),
    Transaction(title: "Coffee", category: "Food", amount: 250, kind: .expense),
    Transaction(title: "Metro Pass", category: "Travel", amount: 800, kind: .expense),
    Transaction(title: "Swift Book", category: "Education", amount: 1200, kind: .expense)
]

print("\nTotal expenses (HOF):  \(totalExpensesUsingHOF(from: transactions))")
print("Total expenses (Loop): \(totalExpensesUsingLoop(from: transactions))")

let categoryReport = spendingReportByCategory(from: transactions)
print("\nSpending Report by Category:")
for (category, total) in categoryReport.sorted(by: { $0.key < $1.key }) {
    print("- \(category): \(total)")
}

let students = [
    Student(name: "Zoya", marks: 88),
    Student(name: "Aarav", marks: 95),
    Student(name: "Kabir", marks: 88),
    Student(name: "Diya", marks: 95)
]
print("\nSorted Students (marks desc, name asc):")
for student in sortStudents(students) {
    print("- \(student.name): \(student.marks)")
}
