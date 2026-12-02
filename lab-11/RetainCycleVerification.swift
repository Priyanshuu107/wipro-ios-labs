import Foundation

/// Extension: Reproduces the Module 1 retain cycle and verifies object release after `[weak self]`.
final class LeakyProfileSession {
    let name: String
    var onComplete: (() -> Void)?

    init(name: String, onDeinit: (() -> Void)? = nil) {
        self.name = name
        self.onDeinit = onDeinit
    }

    private let onDeinit: (() -> Void)?

    func configureCycle() {
        // Strong self capture keeps LeakyProfileSession retained indefinitely.
        onComplete = {
            _ = self.name
        }
    }

    deinit {
        onDeinit?()
    }
}

final class FixedProfileSession {
    let name: String
    var onComplete: (() -> Void)?
    private let onDeinit: (() -> Void)?

    init(name: String, onDeinit: (() -> Void)? = nil) {
        self.name = name
        self.onDeinit = onDeinit
    }

    func configureSafeClosure() {
        onComplete = { [weak self] in
            guard let self else { return }
            _ = self.name
        }
    }

    deinit {
        onDeinit?()
    }
}

enum RetainCycleVerification {
    static func runVerification() -> (leakyDeinitialized: Bool, fixedDeinitialized: Bool) {
        var leakyReleased = false
        do {
            let leaky = LeakyProfileSession(name: "BaselineLeaky") {
                leakyReleased = true
            }
            leaky.configureCycle()
            leaky.onComplete?()
        }

        var fixedReleased = false
        do {
            let fixed = FixedProfileSession(name: "FixedSession") {
                fixedReleased = true
            }
            fixed.configureSafeClosure()
            fixed.onComplete?()
        }

        return (leakyReleased, fixedReleased)
    }
}
