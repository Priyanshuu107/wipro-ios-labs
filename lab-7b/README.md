# Lab 7B: Storyboards, View Hierarchy, and Navigation

## Files
- [CourseNavigationControllers.swift](CourseNavigationControllers.swift) — Programmatic UIKit list/detail navigation using `CourseListViewController`, reusable `CourseTableViewCell`, empty state handling, and initializer-injected `CourseDetailViewController`.

## Navigation Flow Diagram
```
[UINavigationController]
        │
        ▼ (rootViewController)
[CourseListViewController] ──(didSelectRowAt: pushViewController)──▶ [CourseDetailViewController(course:)]
        ▲                                                                        │
        └───────────────────────(Back button: popViewController)─────────────────┘
```

## View Hierarchy Inspection Notes
- `UIWindow` -> `UINavigationController.view` (`UILayoutContainerView`)
  - `UINavigationBar` (top navigation bar)
  - `UIViewControllerWrapperView` -> `CourseListViewController.view`
    - `UITableView` -> `UITableViewCellContentView` inside `CourseTableViewCell` -> `UIStackView` -> 3 `UILabel`s
    - `UILabel` (`emptyStateLabel`, hidden when `courses` is non-empty)
- **Safety Guarantees**: No `@IBOutlet!` force unwraps or global state; `CourseDetailViewController` requires a `CourseRecord` in `init(course:)`, and cell dequeuing safely uses `guard let ... as? CourseTableViewCell`.
