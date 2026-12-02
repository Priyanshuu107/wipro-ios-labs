import Foundation

final class LifecycleLogger {
    static let shared = LifecycleLogger()
    private(set) var entries: [String] = []
    private let formatter: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "HH:mm:ss.SSS"
        return df
    }()

    private init() {}

    func log(_ event: String) {
        let line = "[\(formatter.string(from: Date()))] \(event)"
        entries.append(line)
        print(line)
    }

    func dumpLog() -> String {
        entries.joined(separator: "\n")
    }
}
