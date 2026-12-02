import Foundation

// MARK: - Extension: Profile Model (Required name, optional address & phone)

struct UserProfile {
    let name: String
    let address: String?
    let phone: String?

    var formattedContactSummary: String {
        let cityOrAddress = address?.trimmingCharacters(in: .whitespacesAndNewlines)
        let safeAddress = (cityOrAddress?.isEmpty == false) ? cityOrAddress : nil
        let safePhone = (phone?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false) ? phone : nil

        return "Name: \(name) | Address: \(safeAddress ?? "Not provided") | Phone: \(safePhone ?? "Not provided")"
    }
}

// MARK: - Lookup Function Returning Optional

let studentDirectory: [String: [String: Int]] = [
    "S101": ["Swift": 92, "UIKit": 88],
    "S102": ["Swift": 78],
    "S103": [:]
]

func lookupMarks(studentID: String, subject: String, in directory: [String: [String: Int]]) -> Int? {
    directory[studentID]?[subject]
}

// MARK: - Optional-Handling Techniques

print("=== 1. if let ===")
if let swiftMark = lookupMarks(studentID: "S101", subject: "Swift", in: studentDirectory) {
    print("S101 Swift mark: \(swiftMark)")
} else {
    print("Marks not found for S101 Swift.")
}

if let missingMark = lookupMarks(studentID: "S999", subject: "Swift", in: studentDirectory) {
    print("S999 Swift mark: \(missingMark)")
} else {
    print("Gracefully handled missing student key S999.")
}

print("\n=== 2. guard let ===")
func submitNameForm(rawTextFieldInput: String?) -> String {
    guard let raw = rawTextFieldInput else {
        return "Validation failed: text field has no value."
    }
    let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty else {
        return "Validation failed: name text field cannot be empty."
    }
    return "Accepted student name: \(trimmed)"
}

print(submitNameForm(rawTextFieldInput: nil))
print(submitNameForm(rawTextFieldInput: "   "))
print(submitNameForm(rawTextFieldInput: "  Priyanshu  "))

print("\n=== 3. Optional Chaining & Nil-Coalescing ===")
let profiles: [UserProfile] = [
    UserProfile(name: "Aarav", address: "Bengaluru, KA", phone: "9876543210"),
    UserProfile(name: "Diya", address: nil, phone: ""),
    UserProfile(name: "Rohan", address: "   ", phone: nil)
]

for profile in profiles {
    // Optional chaining `?.uppercased()` + nil-coalescing `??`
    let upperAddress = profile.address?.trimmingCharacters(in: .whitespacesAndNewlines).uppercased() ?? "NO ADDRESS"
    print("\(profile.formattedContactSummary) | Uppercased Address: \(upperAddress)")
}

// Lookup with nil-coalescing fallback for missing dictionary key
let fallbackMark = lookupMarks(studentID: "S102", subject: "SwiftUI", in: studentDirectory) ?? 0
print("S102 SwiftUI mark (defaulted safely): \(fallbackMark)")
