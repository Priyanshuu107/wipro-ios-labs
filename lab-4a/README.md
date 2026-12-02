# Lab 4A: MVC and MVVM

## Files
- [Shared/TaskModels.swift](Shared/TaskModels.swift) — `TaskItem`, `TaskFilter`, `TaskValidationError`, and `TaskValidator`.
- [MVC/MVCTaskListViewController.swift](MVC/MVCTaskListViewController.swift) — UIKit MVC implementation.
- [MVVM/TaskViewModel.swift](MVVM/TaskViewModel.swift) — Framework-agnostic `ObservableObject` ViewModel with validation, completion toggling, deletion, and filtering.
- [MVVM/MVVMTaskListView.swift](MVVM/MVVMTaskListView.swift) — SwiftUI View bound to `TaskViewModel`.
- [Tests/TaskViewModelTests.swift](Tests/TaskViewModelTests.swift) — Extension: Unit tests exercising `TaskViewModel` without launching any UI.

## Architecture Comparison

```
MVC:   [UITableView / Controls] <---> [MVCTaskListViewController] <---> [TaskItem / TaskValidator]
                                      (owns state, filter, UI glue)

MVVM:  [MVVMTaskListView] ---binds---> [TaskViewModel] ---uses---> [TaskItem / TaskValidator]
       (renders state only)            (state, filter, actions)
```

| Aspect | MVC | MVVM |
|--------|-----|------|
| **Responsibility Boundaries** | ViewController manages both UIKit view layout/table callbacks and task list state/filtering. | View renders declarative state; `TaskViewModel` owns state, filtering, and validation. |
| **Testability** | Harder to unit test without instantiating `UIViewController` and calling `loadViewIfNeeded()`. | `TaskViewModel` is pure Swift/Foundation/Combine; tested directly in `TaskViewModelTests`. |
| **Wiring Required** | Manual `tableView.reloadData()` and `errorLabel.isHidden` updates at every mutation site. | SwiftUI `@Published` / `@StateObject` bindings propagate state changes automatically. |
