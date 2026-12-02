import Foundation

struct CourseDetail: Sendable {
    let id: String
    let title: String
    let delayMs: Int
}

enum CourseFetchError: Error, CustomStringConvertible {
    case notFound(id: String)

    var description: String {
        switch self {
        case .notFound(let id):
            return "Course ID '\(id)' failed to load."
        }
    }
}

func fetchCourseDetail(id: String, simulatedDelayMs: Int, shouldFail: Bool = false) async throws -> CourseDetail {
    try Task.checkCancellation()
    try await Task.sleep(nanoseconds: UInt64(simulatedDelayMs) * 1_000_000)
    try Task.checkCancellation()

    if shouldFail {
        throw CourseFetchError.notFound(id: id)
    }
    return CourseDetail(id: id, title: "Course \(id)", delayMs: simulatedDelayMs)
}

// MARK: - 1. Sequential Fetch

func fetchSequentially(specs: [(id: String, delayMs: Int)]) async throws -> [CourseDetail] {
    var results: [CourseDetail] = []
    for spec in specs {
        let detail = try await fetchCourseDetail(id: spec.id, simulatedDelayMs: spec.delayMs)
        results.append(detail)
    }
    return results
}

// MARK: - 2. Concurrent Task Group (Fail-Fast Policy)

func fetchConcurrentlyFailFast(specs: [(id: String, delayMs: Int, fail: Bool)]) async throws -> [CourseDetail] {
    try await withThrowingTaskGroup(of: CourseDetail.self) { group in
        for spec in specs {
            group.addTask {
                try await fetchCourseDetail(id: spec.id, simulatedDelayMs: spec.delayMs, shouldFail: spec.fail)
            }
        }

        var collected: [CourseDetail] = []
        for try await detail in group {
            collected.append(detail)
        }
        return collected.sorted { $0.id < $1.id }
    }
}

// MARK: - 3. Concurrent Task Group (Partial Results Policy)

func fetchConcurrentlyPartialResults(specs: [(id: String, delayMs: Int, fail: Bool)]) async -> (succeeded: [CourseDetail], failed: [String]) {
    await withTaskGroup(of: Result<CourseDetail, Error>.self) { group in
        for spec in specs {
            group.addTask {
                do {
                    let detail = try await fetchCourseDetail(id: spec.id, simulatedDelayMs: spec.delayMs, shouldFail: spec.fail)
                    return .success(detail)
                } catch {
                    return .failure(error)
                }
            }
        }

        var succeeded: [CourseDetail] = []
        var failed: [String] = []
        for await outcome in group {
            switch outcome {
            case .success(let detail):
                succeeded.append(detail)
            case .failure(let error):
                failed.append(String(describing: error))
            }
        }
        return (succeeded.sorted { $0.id < $1.id }, failed)
    }
}

// MARK: - 4. Extension: Concurrency-Limited Task Group

func fetchWithConcurrencyLimit(
    specs: [(id: String, delayMs: Int)],
    maxConcurrent: Int
) async throws -> [CourseDetail] {
    precondition(maxConcurrent > 0, "maxConcurrent must be > 0")

    return try await withThrowingTaskGroup(of: CourseDetail.self) { group in
        var iterator = specs.makeIterator()
        var results: [CourseDetail] = []

        for _ in 0..<maxConcurrent {
            if let next = iterator.next() {
                group.addTask {
                    try await fetchCourseDetail(id: next.id, simulatedDelayMs: next.delayMs)
                }
            }
        }

        while let finished = try await group.next() {
            results.append(finished)
            if let next = iterator.next() {
                group.addTask {
                    try await fetchCourseDetail(id: next.id, simulatedDelayMs: next.delayMs)
                }
            }
        }

        return results.sorted { $0.id < $1.id }
    }
}

// MARK: - Entry Point

@main
struct Lab5CRunner {
    static func main() async {
        let specs = [
            (id: "IOS-101", delayMs: 300),
            (id: "IOS-102", delayMs: 300),
            (id: "IOS-103", delayMs: 300),
            (id: "IOS-104", delayMs: 300)
        ]

        let clock = ContinuousClock()

        do {
            let seqTime = try await clock.measure {
                let items = try await fetchSequentially(specs: specs)
                print("Sequential fetched \(items.count) courses.")
            }
            print("Sequential elapsed: \(seqTime)")

            let concTime = try await clock.measure {
                let items = try await fetchConcurrentlyFailFast(specs: specs.map { ($0.id, $0.delayMs, false) })
                print("Concurrent fetched \(items.count) courses.")
            }
            print("Concurrent elapsed: \(concTime)")

            let boundedTime = try await clock.measure {
                let items = try await fetchWithConcurrencyLimit(specs: specs, maxConcurrent: 2)
                print("Bounded (max=2) fetched \(items.count) courses.")
            }
            print("Bounded (max=2) elapsed: \(boundedTime)")
        } catch {
            print("Unexpected error: \(error)")
        }

        // Failure handling comparison
        let mixedSpecs = [
            (id: "IOS-101", delayMs: 150, fail: false),
            (id: "IOS-BAD", delayMs: 100, fail: true),
            (id: "IOS-103", delayMs: 250, fail: false)
        ]

        print("\n=== Fail-Fast Policy ===")
        do {
            _ = try await fetchConcurrentlyFailFast(specs: mixedSpecs)
        } catch {
            print("Whole group failed fast as designed: \(error)")
        }

        print("\n=== Partial-Results Policy ===")
        let partial = await fetchConcurrentlyPartialResults(specs: mixedSpecs)
        print("Succeeded: \(partial.succeeded.map(\.id)) | Failures: \(partial.failed)")
    }
}
