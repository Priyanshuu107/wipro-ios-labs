import Foundation

// MARK: - 1. Array Operations: Courses

print("=== 1. Array: Course Names ===")
var courses = ["Swift Fundamentals", "UIKit Essentials", "SwiftUI Layouts", "Concurrency in Swift"]
print("Initial courses: \(courses)")

// Add
courses.append("Core Data Basics")
courses.insert("Networking & JSON", at: 2)
print("After add/insert: \(courses)")

// Remove
if let idx = courses.firstIndex(of: "Core Data Basics") {
    courses.remove(at: idx)
}
print("After remove: \(courses)")

// Sort
let sortedCourses = courses.sorted()
print("Sorted alphabetically: \(sortedCourses)")

// Filter
let swiftCourses = courses.filter { $0.localizedCaseInsensitiveContains("Swift") }
print("Filtered (contains 'Swift'): \(swiftCourses)")

// Search
let searchTarget = "Networking & JSON"
if let foundIndex = courses.firstIndex(of: searchTarget) {
    print("Found '\(searchTarget)' at index \(foundIndex)")
} else {
    print("'\(searchTarget)' not found")
}

// MARK: - 2. Set Operations: Unique Student IDs

print("\n=== 2. Set: Deduplicating Student IDs ===")
let rawEnrollments = ["S101", "S102", "S103", "S101", "S104", "S102", "S105", "S103"]
let uniqueStudentIDs = Set(rawEnrollments)
print("Raw IDs (\(rawEnrollments.count)): \(rawEnrollments)")
print("Unique IDs (\(uniqueStudentIDs.count)): \(uniqueStudentIDs.sorted())")

// MARK: - 3. Dictionary Operations: Student Marks

print("\n=== 3. Dictionary: Student Marks ===")
var studentMarks: [String: Int] = [
    "S101": 88,
    "S102": 95,
    "S103": 36,
    "S104": 74,
    "S105": 39
]

if let topper = studentMarks.max(by: { $0.value < $1.value }) {
    print("Topper: \(topper.key) with \(topper.value) marks")
}

let threshold = 40
let belowThreshold = studentMarks
    .filter { $0.value < threshold }
    .sorted { $0.key < $1.key }
print("Students below \(threshold): \(belowThreshold.map { "\($0.key): \($0.value)" })")

// MARK: - 4. Enum & Switch: Task Priority / Order Status

print("\n=== 4. Enum: TaskPriority & OrderStatus ===")
enum TaskPriority: Int, CaseIterable {
    case low = 1
    case medium = 2
    case high = 3
    case critical = 4

    var label: String {
        switch self {
        case .low: return "Low — Handle when free"
        case .medium: return "Medium — Scheduled this sprint"
        case .high: return "High — Prioritize today"
        case .critical: return "Critical — Immediate action required"
        }
    }
}

for priority in TaskPriority.allCases {
    print("Priority \(priority.rawValue): \(priority.label)")
}

enum OrderStatus {
    case placed
    case packed
    case shipped
    case delivered
    case cancelled

    var userFriendlyMessage: String {
        switch self {
        case .placed: return "Order placed and awaiting confirmation."
        case .packed: return "Order is packed at the warehouse."
        case .shipped: return "Order is on the way."
        case .delivered: return "Order delivered."
        case .cancelled: return "Order was cancelled."
        }
    }
}

let currentOrder: OrderStatus = .shipped
print("Order status: \(currentOrder.userFriendlyMessage)")

// MARK: - 5. Extension: Enum with Associated Values

print("\n=== 5. Extension: APIResult<T> with Associated Values ===")
enum APIResult<Value> {
    case success(data: Value, statusCode: Int)
    case failure(message: String, statusCode: Int?)
}

func handleAPIResponse(_ result: APIResult<[String]>) {
    switch result {
    case .success(let courses, let code):
        print("HTTP \(code) — Loaded \(courses.count) courses: \(courses)")
    case .failure(let message, let code):
        let codeLabel = code.map { "HTTP \($0)" } ?? "Network Error"
        print("Request failed [\(codeLabel)]: \(message)")
    }
}

handleAPIResponse(.success(data: swiftCourses, statusCode: 200))
handleAPIResponse(.failure(message: "Course service temporarily unavailable.", statusCode: 503))
handleAPIResponse(.failure(message: "No internet connection.", statusCode: nil))
