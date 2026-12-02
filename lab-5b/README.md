# Lab 5B: `async/await` and `Task`

## Files
- [AsyncCoursesView.swift](AsyncCoursesView.swift) — Implements `CourseCatalogService`, `CourseAsyncViewModel` (`@MainActor`), all four states (`loading`, `loaded`, `empty`, `failed`), cooperative cancellation (`Task.checkCancellation()`), and a Retry action.

## Difference Between Declaring an `async` Function and Creating a `Task`
- **Declaring `func fetchCourses() async throws`**: Only marks the function as capable of suspending at `await` points. It does **not** schedule or execute anything on its own, and can only be called from an existing asynchronous context.
- **Creating `Task { ... }`**: Bridges from synchronous code (such as a SwiftUI button action) into the Swift Concurrency runtime, immediately scheduling a new asynchronous unit of work and returning a `Task` handle that callers can `cancel()` or `await`.
