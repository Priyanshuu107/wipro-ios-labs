import Foundation

// MARK: - 1. Displayable Protocol & Conformances

protocol Displayable {
    var displayTitle: String { get }
    func formattedSummary() -> String
}

struct Student: Displayable {
    let id: String
    let name: String
    let gpa: Double

    var displayTitle: String { "\(name) (\(id))" }

    func formattedSummary() -> String {
        String(format: "Student: %@ | GPA: %.2f", displayTitle, gpa)
    }
}

struct Course: Displayable {
    let code: String
    let title: String
    let credits: Int

    var displayTitle: String { "\(code): \(title)" }

    func formattedSummary() -> String {
        "Course: \(displayTitle) | Credits: \(credits)"
    }
}

// MARK: - 2. Extension on an Existing Type

extension String {
    /// Returns a cleaned single-line preview truncated to `maxLength`.
    func truncated(to maxLength: Int) -> String {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        guard maxLength >= 0, trimmed.count > maxLength else { return trimmed }
        return String(trimmed.prefix(maxLength)) + "..."
    }
}

// MARK: - 3. Extension Protocol & Generic Stack<T>

protocol InspectableContainer {
    associatedtype Element
    var count: Int { get }
    var isEmpty: Bool { get }
    mutating func push(_ element: Element)
    mutating func pop() -> Element?
    func peek() -> Element?
}

struct Stack<T>: InspectableContainer {
    private var storage: [T] = []

    var count: Int { storage.count }
    var isEmpty: Bool { storage.isEmpty }

    mutating func push(_ element: T) {
        storage.append(element)
    }

    mutating func pop() -> T? {
        storage.popLast()
    }

    func peek() -> T? {
        storage.last
    }
}

// MARK: - 4. Generic Function with Protocol Constraint

func printAllSummaries<T: Displayable>(for items: [T]) -> [String] {
    let summaries = items.map { $0.formattedSummary() }
    for summary in summaries {
        print(summary)
    }
    return summaries
}

// MARK: - Execution & Assertions (8 checks)

let students = [
    Student(id: "S101", name: "Aarav", gpa: 3.85),
    Student(id: "S102", name: "Diya", gpa: 3.92)
]
let courses = [
    Course(code: "IOS-101", title: "Swift Foundations", credits: 4),
    Course(code: "IOS-204", title: "Concurrency", credits: 3)
]

let studentSummaries = printAllSummaries(for: students)
let courseSummaries = printAllSummaries(for: courses)

// Invalid constrained call (compile-time error if uncommented because `Int` does not conform to `Displayable`):
// _ = printAllSummaries(for: [1, 2, 3])

// Assertions
assert(studentSummaries.count == 2, "Expected 2 student summaries")
assert(courseSummaries[0].contains("IOS-101"), "Expected course code in summary")
assert("   Swift Protocols and Generics   ".truncated(to: 15) == "Swift Protocols...", "String truncation failed")

// Test Stack<Int> via InspectableContainer
var intStack = Stack<Int>()
assert(intStack.isEmpty, "New Int stack must be empty")
intStack.push(10)
intStack.push(20)
assert(intStack.peek() == 20, "Peek should return top element 20")
assert(intStack.count == 2, "Int stack count should be 2")
assert(intStack.pop() == 20, "Pop should return 20")
assert(intStack.pop() == 10 && intStack.isEmpty, "Int stack should become empty after popping last item")

// Test Stack<String>
var stringStack = Stack<String>()
stringStack.push("Swift")
stringStack.push("UIKit")
assert(stringStack.peek() == "UIKit", "String stack peek failed")

print("\nAll assertions passed successfully!")
