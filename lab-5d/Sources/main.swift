import Foundation

// MARK: - 1. Unsafe Shared Mutable State (Data Race Demonstration)

/// Intentionally unchecked reference type representing shared mutable state without synchronization.
final class UnsafeCounter: @unchecked Sendable {
    var value: Int = 0

    func increment() {
        let current = value
        // Yield briefly to widen the read-modify-write race window in demonstrations.
        value = current + 1
    }
}

// MARK: - 2. Safe Synchronization Using an Actor

actor SafeCounter {
    private(set) var value: Int = 0

    func increment() {
        value += 1
    }

    func reset() {
        value = 0
    }
}

// MARK: - 3. Sendable Value Type Passed Safely Across Concurrency Boundaries

struct CounterEvent: Sendable {
    let workerID: Int
    let delta: Int
}

func recordEvents(_ events: [CounterEvent], into counter: SafeCounter) async {
    for event in events {
        for _ in 0..<event.delta {
            await counter.increment()
        }
    }
}

// MARK: - 4. Runner & Repeated Concurrency Stress Test (Extension)

@main
struct Lab5DRunner {
    static func main() async {
        let workers = 8
        let incrementsPerWorker = 1000
        let expectedTotal = workers * incrementsPerWorker

        // Unsafe version (may lose updates under concurrent scheduling)
        let unsafeCounter = UnsafeCounter()
        await withTaskGroup(of: Void.self) { group in
            for _ in 0..<workers {
                group.addTask {
                    for _ in 0..<incrementsPerWorker {
                        unsafeCounter.increment()
                    }
                }
            }
        }
        print("UnsafeCounter final value: \(unsafeCounter.value) (expected \(expectedTotal))")

        // Safe actor version repeated across multiple iterations
        let safeCounter = SafeCounter()
        let rounds = 5
        for round in 1...rounds {
            await safeCounter.reset()
            let events = (0..<workers).map { CounterEvent(workerID: $0, delta: incrementsPerWorker) }

            await withTaskGroup(of: Void.self) { group in
                for event in events {
                    group.addTask {
                        await recordEvents([event], into: safeCounter)
                    }
                }
            }

            let actual = await safeCounter.value
            assert(actual == expectedTotal, "Round \(round) failed: got \(actual), expected \(expectedTotal)")
            print("SafeCounter round \(round): \(actual)/\(expectedTotal) (exact match)")
        }
    }
}
