import Combine
import Foundation

/// MVVM ViewModel: Owns state, validation, and filtering completely independent of UIKit/SwiftUI.
final class TaskViewModel: ObservableObject {
    @Published private(set) var tasks: [TaskItem]
    @Published var selectedFilter: TaskFilter = .all
    @Published var newTaskTitle: String = ""
    @Published private(set) var errorMessage: String?

    init(initialTasks: [TaskItem] = []) {
        self.tasks = initialTasks
    }

    var filteredTasks: [TaskItem] {
        switch selectedFilter {
        case .all:
            return tasks
        case .pending:
            return tasks.filter { !$0.isCompleted }
        case .completed:
            return tasks.filter { $0.isCompleted }
        }
    }

    @discardableResult
    func addTask() -> Bool {
        do {
            let validTitle = try TaskValidator.validatedTitle(newTaskTitle)
            tasks.append(TaskItem(title: validTitle))
            newTaskTitle = ""
            errorMessage = nil
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func toggleCompletion(for id: UUID) {
        guard let index = tasks.firstIndex(where: { $0.id == id }) else { return }
        tasks[index].isCompleted.toggle()
    }

    func deleteTask(id: UUID) {
        tasks.removeAll { $0.id == id }
    }

    func deleteTasks(at offsets: IndexSet) {
        let idsToDelete = offsets.compactMap { index in
            filteredTasks.indices.contains(index) ? filteredTasks[index].id : nil
        }
        tasks.removeAll { idsToDelete.contains($0.id) }
    }
}
