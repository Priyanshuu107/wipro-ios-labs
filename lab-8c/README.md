# Lab 8C: State Management

## Files
- [CourseStateSyncView.swift](CourseStateSyncView.swift) — Demonstrates `@State`, `@StateObject`, `@Binding`, `ObservableObject` (`CourseFavoritesStore`), synchronized list/detail favourites, and `UserDefaults` persistence.

## State Wrappers Explained
- **`@State`**: Used for private, view-local UI state (`searchText`, `showFavoritesOnly`, `showLocalNotesTip`) that no sibling or parent screen needs to observe.
- **`@StateObject`**: Used in `CourseStateListView` to instantiate and own the lifecycle of `CourseFavoritesStore` once across view re-renders.
- **`@Binding`**: Passed to `FavoriteHeartButton` and `CourseStateDetailView` so child views can read and mutate parent/store-owned state without owning a second copy.

## When State Should Be Local vs. Shared
Keep state **local** (`@State`) when it affects only one view's presentation (search bar text, toggle switches, sheet visibility). Elevate state into a **shared observable model** (`CourseFavoritesStore`) when multiple screens (list + detail) must display and mutate the same source of truth in sync.
