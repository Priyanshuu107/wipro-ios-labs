import Foundation

struct Student {
    let name: String
    let score: Int
}

// MARK: - 1. Sorting Students with Closures (Trailing + Shorthand vs Explicit Parameter Names)

let roster = [
    Student(name: "Rohan", score: 82),
    Student(name: "Aarav", score: 94),
    Student(name: "Diya", score: 91),
    Student(name: "Meera", score: 87)
]

// Trailing closure + shorthand argument names ($0, $1)
let sortedShorthand = roster.sorted { $0.score > $1.score }
print("Sorted (shorthand): \(sortedShorthand.map { "\($0.name):\($0.score)" })")

// Rewritten with explicit parameter names and return type for clarity
let sortedExplicit = roster.sorted(by: { (first: Student, second: Student) -> Bool in
    return first.score > second.score
})
print("Sorted (explicit):  \(sortedExplicit.map { "\($0.name):\($0.score)" })")

// MARK: - 2. Simulated Async-Style Operation with Completion Closure

/// Accepts an escaping completion closure because the callback may outlive the function call frame
/// if dispatched asynchronously (here invoked synchronously after simulated work for CLI determinism).
func fetchCourseSummary(courseCode: String, completion: @escaping (Result<String, Error>) -> Void) {
    print("Simulating fetch for \(courseCode)...")
    if courseCode.isEmpty {
        completion(.failure(NSError(domain: "Lab2B", code: 400, userInfo: [NSLocalizedDescriptionKey: "Empty course code"])))
    } else {
        completion(.success("\(courseCode): Swift Closures & Capture Lists"))
    }
}

// Trailing-closure syntax
fetchCourseSummary(courseCode: "IOS-202") { result in
    switch result {
    case .success(let summary):
        print("Completion received -> \(summary)")
    case .failure(let error):
        print("Completion error -> \(error.localizedDescription)")
    }
}

// MARK: - 3. Counter Closure & Captured State

/// Returns a closure that captures `count` by reference in heap-allocated closure context.
/// Each call to `makeCounter` creates an independent captured `count` variable whose lifetime
/// matches the returned closure.
func makeCounter(start: Int = 0, step: Int = 1) -> () -> Int {
    var count = start
    return {
        count += step
        return count
    }
}

let counterA = makeCounter(start: 0, step: 1)
let counterB = makeCounter(start: 100, step: 5)
print("\nCounter A: \(counterA()), \(counterA()), \(counterA())")
print("Counter B: \(counterB()), \(counterB()) (independent captured state)")

// MARK: - 4. Avoiding Retain Cycles in Long-Lived Objects Storing Closures

final class TaskScheduler {
    let ownerName: String
    // Long-lived stored closure property. If it captures `self` strongly, `TaskScheduler` leaks.
    var onTick: (() -> Void)?

    init(ownerName: String) {
        self.ownerName = ownerName
        print("[Lifecycle] TaskScheduler(\(ownerName)) init")
    }

    func registerTickHandler() {
        // `[weak self]` breaks the strong reference cycle:
        // TaskScheduler -> onTick -> (weak) self
        onTick = { [weak self] in
            guard let self else {
                print("[Tick] Owner was released; skipping work.")
                return
            }
            print("[Tick] Executing scheduled work for \(self.ownerName)")
        }
    }

    deinit {
        print("[Lifecycle] TaskScheduler(\(ownerName)) deinit")
    }
}

print("\n=== Retain Cycle Prevention ===")
do {
    let scheduler = TaskScheduler(ownerName: "Lab2B-Runner")
    scheduler.registerTickHandler()
    scheduler.onTick?()
}
print("Exited scheduler scope — deinit logged above confirms no retain cycle.")

// MARK: - 5. Extension: Retry Helper Accepting an Operation Closure

/// Retries a throwing operation up to `maxAttempts` times until it succeeds or exhausts attempts.
func retry<T>(maxAttempts: Int, operation: () throws -> T) rethrows -> T {
    precondition(maxAttempts >= 1, "maxAttempts must be at least 1")
    var lastError: Error?
    for attempt in 1...maxAttempts {
        do {
            return try operation()
        } catch {
            lastError = error
            print("[Retry] Attempt \(attempt)/\(maxAttempts) failed: \(error.localizedDescription)")
        }
    }
    // Reached only when all attempts threw an error.
    // Re-run once or force-unwrap avoided by throwing the captured error via typed helper:
    if let error = lastError {
        throw error
    }
    fatalError("Unreachable: maxAttempts >= 1 guarantees at least one execution.")
}

enum TransientError: LocalizedError {
    case temporaryFailure
    var errorDescription: String? { "Temporary network glitch" }
}

print("\n=== Extension: Retry Helper ===")
var simulatedAttempt = 0
do {
    let payload = try retry(maxAttempts: 3) {
        simulatedAttempt += 1
        if simulatedAttempt < 3 {
            throw TransientError.temporaryFailure
        }
        return "Payload loaded on attempt #\(simulatedAttempt)"
    }
    print("Retry succeeded: \(payload)")
} catch {
    print("Retry exhausted: \(error.localizedDescription)")
}
