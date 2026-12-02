# Lab 8B: Navigation and Basic Template

## Files
- [CourseNavigationApp.swift](CourseNavigationApp.swift) — `@main App` entry point with `WindowGroup`, `NavigationStack(path:)`, `NavigationLink`, toolbar actions, search route, deep-link route (`onOpenURL`), and predictable back/pop-to-root navigation.

## How the `@main App` Entry Point Differs From an Individual `View`
- **`App` (`Lab8BNavigationApp`)**: Conforms to SwiftUI's `App` protocol, marks the process entry point (`@main`), and returns one or more `Scene`s (such as `WindowGroup`) that manage app-wide windows and lifecycle transitions.
- **`View` (`TopicNavigationRootView`, `TopicDetailView`)**: Represents a unit of UI rendered *inside* a scene's window. Views are lightweight value structs recomputed whenever their state changes, whereas the `App` coordinates the top-level scenes.
