import Foundation

// MARK: - Models & Extension Helper

struct StudentReport {
    let name: String
    let rollNumber: String
    let marks: [Double]
    let attendancePercentage: Double
}

enum ValidationIssue: CustomStringConvertible {
    case invalidMarkCount(expected: Int, actual: Int)
    case outOfRangeMark(index: Int, value: Double)
    case invalidAttendance(Double)

    var description: String {
        switch self {
        case .invalidMarkCount(let expected, let actual):
            return "Expected \(expected) subject marks, got \(actual)."
        case .outOfRangeMark(let index, let value):
            return "Subject #\(index + 1) mark (\(value)) must be between 0 and 100."
        case .invalidAttendance(let value):
            return "Attendance (\(value)%) must be between 0 and 100."
        }
    }
}

struct EvaluationResult {
    let total: Double
    let average: Double
    let percentage: Double
    let passed: Bool
    let gradeIfElse: String
    let gradeSwitch: String
    let remarks: String
}

/// Extension: Reusable grade and result calculator.
func evaluateStudent(
    _ student: StudentReport,
    passingMark: Double = 40.0,
    minimumAttendance: Double = 75.0
) -> Result<EvaluationResult, ValidationIssue> {
    let expectedSubjects = 5
    guard student.marks.count == expectedSubjects else {
        return .failure(.invalidMarkCount(expected: expectedSubjects, actual: student.marks.count))
    }

    for (idx, mark) in student.marks.enumerated() {
        if mark < 0.0 || mark > 100.0 {
            return .failure(.outOfRangeMark(index: idx, value: mark))
        }
    }

    guard student.attendancePercentage >= 0.0 && student.attendancePercentage <= 100.0 else {
        return .failure(.invalidAttendance(student.attendancePercentage))
    }

    var total: Double = 0.0
    for mark in student.marks {
        total += mark // compound-assignment operator
    }

    let maxTotal: Double = Double(expectedSubjects) * 100.0
    let average: Double = total / Double(expectedSubjects)
    let percentage: Double = (total / maxTotal) * 100.0

    let passedAllSubjects = student.marks.allSatisfy { $0 >= passingMark }
    let hasEnoughAttendance = student.attendancePercentage >= minimumAttendance
    let passed = passedAllSubjects && hasEnoughAttendance

    // 1. Grade using if / else
    let gradeIfElse: String
    if !passed {
        gradeIfElse = "F"
    } else if percentage >= 90 {
        gradeIfElse = "A+"
    } else if percentage >= 80 {
        gradeIfElse = "A"
    } else if percentage >= 70 {
        gradeIfElse = "B"
    } else if percentage >= 60 {
        gradeIfElse = "C"
    } else if percentage >= 40 {
        gradeIfElse = "D"
    } else {
        gradeIfElse = "F"
    }

    // 2. Grade using switch with range matching
    let gradeSwitch: String
    switch (passed, percentage) {
    case (false, _):
        gradeSwitch = "F"
    case (true, 90...100):
        gradeSwitch = "A+"
    case (true, 80..<90):
        gradeSwitch = "A"
    case (true, 70..<80):
        gradeSwitch = "B"
    case (true, 60..<70):
        gradeSwitch = "C"
    case (true, 40..<60):
        gradeSwitch = "D"
    default:
        gradeSwitch = "F"
    }

    let remarks: String
    if !passedAllSubjects {
        remarks = "Failed due to mark below \(Int(passingMark)) in one or more subjects."
    } else if !hasEnoughAttendance {
        remarks = "Failed due to low attendance (< \(Int(minimumAttendance))%)."
    } else {
        remarks = "Promoted."
    }

    return .success(
        EvaluationResult(
            total: total,
            average: average,
            percentage: percentage,
            passed: passed,
            gradeIfElse: gradeIfElse,
            gradeSwitch: gradeSwitch,
            remarks: remarks
        )
    )
}

func printFormattedReport(for student: StudentReport) {
    print("--------------------------------------------------")
    print("Student: \(student.name) (Roll: \(student.rollNumber))")
    print("Marks: \(student.marks) | Attendance: \(student.attendancePercentage)%")

    switch evaluateStudent(student) {
    case .success(let res):
        print(
            String(
                format: "Total: %.1f/500 | Avg: %.2f | Pct: %.2f%% | Status: %@ | Grade(if/else): %@ | Grade(switch): %@",
                res.total,
                res.average,
                res.percentage,
                res.passed ? "PASS" : "FAIL",
                res.gradeIfElse,
                res.gradeSwitch
            )
        )
        print("Remarks: \(res.remarks)")
    case .failure(let issue):
        print("Validation Error: \(issue)")
    }
}

// MARK: - Operator Demonstrations

func demonstrateOperators() {
    print("=== Operator Demonstrations ===")

    // Arithmetic operators
    let a = 24
    let b = 5
    print("Arithmetic: \(a) + \(b) = \(a + b), \(a) - \(b) = \(a - b), \(a) * \(b) = \(a * b), \(a) / \(b) = \(a / b), \(a) % \(b) = \(a % b)")

    // Comparison operators
    let scoreA = 85
    let scoreB = 90
    print("Comparison: scoreA == scoreB -> \(scoreA == scoreB), scoreA != scoreB -> \(scoreA != scoreB), scoreA < scoreB -> \(scoreA < scoreB), scoreB >= 90 -> \(scoreB >= 90)")

    // Logical operators
    let attendanceOk = true
    let assignmentSubmitted = false
    let eligibleForHonors = attendanceOk && assignmentSubmitted
    let eligibleForMakeup = attendanceOk || assignmentSubmitted
    print("Logical: && -> \(eligibleForHonors), || -> \(eligibleForMakeup), ! -> \(!assignmentSubmitted)")

    // Compound-assignment operators
    var bonusPoints = 10
    bonusPoints += 5
    bonusPoints -= 3
    bonusPoints *= 2
    print("Compound assignment final bonusPoints: \(bonusPoints)")

    // Nil-coalescing operator
    let nickname: String? = nil
    let displayName = nickname ?? "Anonymous Student"
    print("Nil-coalescing: \(displayName)")
}

// MARK: - Main Execution & Boundary Test Cases

demonstrateOperators()

let testCases: [StudentReport] = [
    StudentReport(name: "Aarav Sharma", rollNumber: "IOS-101", marks: [95, 92, 88, 91, 94], attendancePercentage: 92.0),
    StudentReport(name: "Diya Patel", rollNumber: "IOS-102", marks: [100, 100, 100, 100, 100], attendancePercentage: 100.0),
    StudentReport(name: "Rohan Verma", rollNumber: "IOS-103", marks: [40, 40, 40, 40, 40], attendancePercentage: 75.0),
    StudentReport(name: "Sneha Nair", rollNumber: "IOS-104", marks: [85, 80, 35, 78, 82], attendancePercentage: 90.0),
    StudentReport(name: "Kiran Rao", rollNumber: "IOS-105", marks: [0, 0, 0, 0, 0], attendancePercentage: 80.0),
    StudentReport(name: "Meera Iyer", rollNumber: "IOS-106", marks: [82, 84, 79, 88, 81], attendancePercentage: 65.0),
    StudentReport(name: "Vikram Das", rollNumber: "IOS-107", marks: [75, 105, 80, 70, 65], attendancePercentage: 85.0),
    StudentReport(name: "Ananya Sen", rollNumber: "IOS-108", marks: [75, 82, 80, 70, 65], attendancePercentage: -5.0),
    StudentReport(name: "Kabir Mehta", rollNumber: "IOS-109", marks: [-1, 70, 75, 80, 85], attendancePercentage: 88.0)
]

print("\n=== Student Evaluations ===")
for student in testCases {
    printFormattedReport(for: student)
}
