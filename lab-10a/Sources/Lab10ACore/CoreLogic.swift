import Foundation

public enum GradeError: Error, Equatable {
    case invalidMark(Double)
    case invalidAttendance(Double)
}

public enum GradeCalculator {
    public static func calculateGrade(marks: [Double], attendance: Double) throws -> String {
        guard (0.0...100.0).contains(attendance) else {
            throw GradeError.invalidAttendance(attendance)
        }
        guard !marks.isEmpty else {
            throw GradeError.invalidMark(-1)
        }
        for mark in marks {
            guard (0.0...100.0).contains(mark) else {
                throw GradeError.invalidMark(mark)
            }
        }
        guard attendance >= 75.0, marks.allSatisfy({ $0 >= 40.0 }) else {
            return "F"
        }
        let average = marks.reduce(0.0, +) / Double(marks.count)
        switch average {
        case 90...100: return "A+"
        case 80..<90: return "A"
        case 70..<80: return "B"
        case 60..<70: return "C"
        default: return "D"
        }
    }
}

public enum FormValidator {
    public static func isValidRegistration(name: String, email: String) -> Bool {
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard cleanName.count >= 2 else { return false }
        let parts = cleanEmail.split(separator: "@", omittingEmptySubsequences: false)
        return parts.count == 2 && !parts[0].isEmpty && parts[1].contains(".") && !cleanEmail.contains(" ")
    }
}

public struct StudyTask: Identifiable, Equatable {
    public let id: UUID
    public var title: String
    public var isDone: Bool

    public init(id: UUID = UUID(), title: String, isDone: Bool = false) {
        self.id = id
        self.title = title
        self.isDone = isDone
    }
}

public final class StudyTaskViewModel {
    public private(set) var tasks: [StudyTask] = []

    public init(initialTasks: [StudyTask] = []) {
        self.tasks = initialTasks
    }

    @discardableResult
    public func addTask(title: String) -> Bool {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }
        tasks.append(StudyTask(title: trimmed))
        return true
    }

    public func toggleTask(id: UUID) {
        guard let index = tasks.firstIndex(where: { $0.id == id }) else { return }
        tasks[index].isDone.toggle()
    }

    public func completedCount() -> Int {
        tasks.filter(\.isDone).count
    }
}

// Extension: Async service + deterministic mock support
public protocol CourseDirectoryServicing {
    func fetchCourseTitles() async throws -> [String]
}

public struct CourseDirectoryLoader {
    private let service: CourseDirectoryServicing

    public init(service: CourseDirectoryServicing) {
        self.service = service
    }

    public func loadSortedTitles() async throws -> [String] {
        let titles = try await service.fetchCourseTitles()
        return titles.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .sorted()
    }
}
