import Foundation

enum TaskFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case pending = "Pending"
    case completed = "Completed"

    var id: String { rawValue }
}

enum TaskValidationError: Error, Equatable, LocalizedError {
    case emptyTitle
    case titleTooLong(max: Int)

    var errorDescription: String? {
        switch self {
        case .emptyTitle:
            return "Task title cannot be empty."
        case .titleTooLong(let max):
            return "Task title cannot exceed \(max) characters."
        }
    }
}

struct TaskItem: Identifiable, Equatable {
    let id: UUID
    var title: String
    var isCompleted: Bool

    init(id: UUID = UUID(), title: String, isCompleted: Bool = false) {
        self.id = id
        self.title = title
        self.isCompleted = isCompleted
    }
}

enum TaskValidator {
    static let maxTitleLength = 60

    static func validatedTitle(_ rawTitle: String) throws -> String {
        let trimmed = rawTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            throw TaskValidationError.emptyTitle
        }
        guard trimmed.count <= maxTitleLength else {
            throw TaskValidationError.titleTooLong(max: maxTitleLength)
        }
        return trimmed
    }
}
