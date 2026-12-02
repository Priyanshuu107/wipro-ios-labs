#if canImport(UIKit)
import UIKit

/// MVC Version: The ViewController owns the task array, filtering, validation calls,
/// UITableViewDataSource/Delegate, and UI updates directly.
final class MVCTaskListViewController: UIViewController {
    private var tasks: [TaskItem] = [
        TaskItem(title: "Review Swift optionals"),
        TaskItem(title: "Build MVC prototype", isCompleted: true)
    ]
    private var activeFilter: TaskFilter = .all

    private let titleField: UITextField = {
        let field = UITextField()
        field.placeholder = "New task title..."
        field.borderStyle = .roundedRect
        return field
    }()

    private let addButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "Add"
        return UIButton(configuration: config)
    }()

    private let filterControl: UISegmentedControl = {
        let control = UISegmentedControl(items: TaskFilter.allCases.map(\.rawValue))
        control.selectedSegmentIndex = 0
        return control
    }()

    private let errorLabel: UILabel = {
        let label = UILabel()
        label.textColor = .systemRed
        label.font = .preferredFont(forTextStyle: .footnote)
        label.isHidden = true
        return label
    }()

    private let tableView = UITableView(frame: .zero, style: .plain)

    private var visibleTasks: [TaskItem] {
        switch activeFilter {
        case .all: return tasks
        case .pending: return tasks.filter { !$0.isCompleted }
        case .completed: return tasks.filter { $0.isCompleted }
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Tasks (MVC)"
        setupUI()
    }

    private func setupUI() {
        addButton.addTarget(self, action: #selector(didTapAdd), for: .touchUpInside)
        filterControl.addTarget(self, action: #selector(didChangeFilter), for: .valueChanged)

        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "TaskCell")

        let inputRow = UIStackView(arrangedSubviews: [titleField, addButton])
        inputRow.axis = .horizontal
        inputRow.spacing = 8

        let rootStack = UIStackView(arrangedSubviews: [inputRow, errorLabel, filterControl, tableView])
        rootStack.axis = .vertical
        rootStack.spacing = 12
        rootStack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(rootStack)
        NSLayoutConstraint.activate([
            rootStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            rootStack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            rootStack.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
            rootStack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }

    @objc private func didTapAdd() {
        do {
            let validTitle = try TaskValidator.validatedTitle(titleField.text ?? "")
            tasks.append(TaskItem(title: validTitle))
            titleField.text = ""
            errorLabel.isHidden = true
            tableView.reloadData()
        } catch {
            errorLabel.text = error.localizedDescription
            errorLabel.isHidden = false
        }
    }

    @objc private func didChangeFilter() {
        let index = filterControl.selectedSegmentIndex
        if TaskFilter.allCases.indices.contains(index) {
            activeFilter = TaskFilter.allCases[index]
            tableView.reloadData()
        }
    }
}

extension MVCTaskListViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        visibleTasks.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "TaskCell", for: indexPath)
        let task = visibleTasks[indexPath.row]
        var content = cell.defaultContentConfiguration()
        content.text = task.title
        cell.contentConfiguration = content
        cell.accessoryType = task.isCompleted ? .checkmark : .none
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let targetID = visibleTasks[indexPath.row].id
        if let idx = tasks.firstIndex(where: { $0.id == targetID }) {
            tasks[idx].isCompleted.toggle()
        }
        tableView.reloadData()
    }

    func tableView(
        _ tableView: UITableView,
        commit editingStyle: UITableViewCell.EditingStyle,
        forRowAt indexPath: IndexPath
    ) {
        guard editingStyle == .delete else { return }
        let targetID = visibleTasks[indexPath.row].id
        tasks.removeAll { $0.id == targetID }
        tableView.reloadData()
    }
}
#endif
