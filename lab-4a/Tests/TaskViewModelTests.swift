#if canImport(XCTest)
import XCTest

final class TaskViewModelTests: XCTestCase {
    func testAddValidTaskTrimsWhitespaceAndClearsInput() {
        let vm = TaskViewModel()
        vm.newTaskTitle = "  Learn MVVM  "

        let added = vm.addTask()

        XCTAssertTrue(added)
        XCTAssertEqual(vm.tasks.count, 1)
        XCTAssertEqual(vm.tasks.first?.title, "Learn MVVM")
        XCTAssertEqual(vm.newTaskTitle, "")
        XCTAssertNil(vm.errorMessage)
    }

    func testAddEmptyTaskSetsErrorAndDoesNotAppend() {
        let vm = TaskViewModel()
        vm.newTaskTitle = "   "

        let added = vm.addTask()

        XCTAssertFalse(added)
        XCTAssertTrue(vm.tasks.isEmpty)
        XCTAssertEqual(vm.errorMessage, TaskValidationError.emptyTitle.errorDescription)
    }

    func testToggleCompletionAndFilterTransitions() {
        let taskA = TaskItem(title: "Task A", isCompleted: false)
        let taskB = TaskItem(title: "Task B", isCompleted: true)
        let vm = TaskViewModel(initialTasks: [taskA, taskB])

        vm.selectedFilter = .pending
        XCTAssertEqual(vm.filteredTasks.map(\.title), ["Task A"])

        vm.toggleCompletion(for: taskA.id)
        XCTAssertTrue(vm.filteredTasks.isEmpty)

        vm.selectedFilter = .completed
        XCTAssertEqual(vm.filteredTasks.count, 2)
    }

    func testDeleteTaskRemovesOnlyMatchingID() {
        let taskA = TaskItem(title: "Task A")
        let taskB = TaskItem(title: "Task B")
        let vm = TaskViewModel(initialTasks: [taskA, taskB])

        vm.deleteTask(id: taskA.id)

        XCTAssertEqual(vm.tasks.map(\.id), [taskB.id])
    }
}
#endif
