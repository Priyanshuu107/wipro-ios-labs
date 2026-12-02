import Foundation

// MARK: - ValidationError Enum

enum ValidationError: Error, Equatable {
    case emptyName
    case invalidMark(Double)
    case invalidID(String)

    var userMessage: String {
        switch self {
        case .emptyName:
            return "Student name cannot be empty."
        case .invalidMark(let value):
            return "Mark \(value) is out of range; enter a value between 0 and 100."
        case .invalidID(let id):
            return "Student ID '\(id)' is invalid; expected format like S101."
        }
    }
}

struct RegisteredStudent {
    let id: String
    let name: String
    let mark: Double
}

// MARK: - 1. Throwing Registration Function

func registerStudent(id: String, name: String, mark: Double) throws -> RegisteredStudent {
    let cleanID = id.trimmingCharacters(in: .whitespacesAndNewlines)
    guard cleanID.hasPrefix("S"), cleanID.count >= 4, Int(cleanID.dropFirst()) != nil else {
        throw ValidationError.invalidID(id)
    }

    let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !cleanName.isEmpty else {
        throw ValidationError.emptyName
    }

    guard (0.0...100.0).contains(mark) else {
        throw ValidationError.invalidMark(mark)
    }

    return RegisteredStudent(id: cleanID, name: cleanName, mark: mark)
}

// MARK: - 2. Comparing `throws`, Optional (`T?`), and `Result<T, Error>`

/// Optional return loses the failure reason (caller only gets `nil`).
func parseMarkOptional(_ raw: String) -> Double? {
    guard let value = Double(raw), (0.0...100.0).contains(value) else { return nil }
    return value
}

/// Result keeps typed error information as a value for async callbacks or deferred inspection.
func registerStudentResult(id: String, name: String, mark: Double) -> Result<RegisteredStudent, ValidationError> {
    do {
        return .success(try registerStudent(id: id, name: name, mark: mark))
    } catch let error as ValidationError {
        return .failure(error)
    } catch {
        return .failure(.emptyName)
    }
}

// MARK: - 3. Extension: Simulated Network Response Wrapped in Result

enum NetworkError: Error {
    case offline
    case timeout
    case serverError(statusCode: Int)
}

struct UserFacingError: Error {
    let title: String
    let message: String
}

func simulateNetworkFetch(scenario: String) -> Result<String, NetworkError> {
    switch scenario {
    case "ok":
        return .success("{\"courses\": 4}")
    case "offline":
        return .failure(.offline)
    case "timeout":
        return .failure(.timeout)
    default:
        return .failure(.serverError(statusCode: 503))
    }
}

func mapToUserFacingError(_ result: Result<String, NetworkError>) -> Result<String, UserFacingError> {
    result.mapError { error in
        switch error {
        case .offline:
            return UserFacingError(title: "No Internet", message: "Check your Wi-Fi or cellular connection and try again.")
        case .timeout:
            return UserFacingError(title: "Request Timed Out", message: "The server took too long to respond.")
        case .serverError(let code):
            return UserFacingError(title: "Server Unavailable", message: "Received HTTP \(code). Please retry shortly.")
        }
    }
}

// MARK: - Test Execution

let inputs: [(id: String, name: String, mark: Double)] = [
    ("S101", "Aarav Sharma", 91.5),
    ("S102", "   ", 85.0),
    ("S103", "Diya Patel", 110.0),
    ("BAD1", "Rohan Verma", 72.0),
    ("S104", "Meera Nair", -5.0),
    ("S105", "Kabir Das", 0.0)
]

print("=== Registration Tests (do / catch) ===")
for input in inputs {
    do {
        let student = try registerStudent(id: input.id, name: input.name, mark: input.mark)
        print("SUCCESS -> Registered \(student.id): \(student.name) (\(student.mark))")
    } catch let validationError as ValidationError {
        print("HANDLED ERROR -> \(validationError.userMessage)")
    } catch {
        print("UNEXPECTED ERROR -> \(error)")
    }
}

print("\n=== Optional vs Result Comparison ===")
print("Optional parse '88.5': \(String(describing: parseMarkOptional("88.5")))")
print("Optional parse 'abc':  \(String(describing: parseMarkOptional("abc")))")
print("Result failure preserves reason: \(registerStudentResult(id: "X1", name: "Test", mark: 80))")

print("\n=== Extension: Simulated Network Result Mapping ===")
for scenario in ["ok", "offline", "timeout", "503"] {
    let mapped = mapToUserFacingError(simulateNetworkFetch(scenario: scenario))
    switch mapped {
    case .success(let json):
        print("[\(scenario)] Data: \(json)")
    case .failure(let friendly):
        print("[\(scenario)] Alert '\(friendly.title)': \(friendly.message)")
    }
}
