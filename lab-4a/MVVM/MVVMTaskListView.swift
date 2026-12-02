import SwiftUI

struct MVVMTaskListView: View {
    @StateObject private var viewModel = TaskViewModel(initialTasks: [
        TaskItem(title: "Extract ViewModel logic"),
        TaskItem(title: "Write unit tests", isCompleted: false)
    ])

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                HStack {
                    TextField("New task title...", text: $viewModel.newTaskTitle)
                        .textFieldStyle(.roundedBorder)
                    Button("Add") {
                        viewModel.addTask()
                    }
                    .buttonStyle(.borderedProminent)
                }

                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                Picker("Filter", selection: $viewModel.selectedFilter) {
                    ForEach(TaskFilter.allCases) { filter in
                        Text(filter.rawValue).tag(filter)
                    }
                }
                .pickerStyle(.segmented)

                if viewModel.filteredTasks.isEmpty {
                    ContentUnavailableView("No Tasks", systemImage: "checklist")
                } else {
                    List {
                        ForEach(viewModel.filteredTasks) { task in
                            Button {
                                viewModel.toggleCompletion(for: task.id)
                            } label: {
                                HStack {
                                    Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                                        .foregroundStyle(task.isCompleted ? .green : .secondary)
                                    Text(task.title)
                                        .strikethrough(task.isCompleted)
                                        .foregroundStyle(.primary)
                                }
                            }
                        }
                        .onDelete(perform: viewModel.deleteTasks)
                    }
                    .listStyle(.plain)
                }
            }
            .padding()
            .navigationTitle("Tasks (MVVM)")
        }
    }
}
