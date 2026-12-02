# Lab 8A: SwiftUI App Structure and Views

## Files
- [CourseExplorerView.swift](CourseExplorerView.swift) — Multi-view Course Explorer built with `VStack`, `HStack`, `ZStack`, `ScrollView`, `List`, reusable `CourseCardView`, empty state (`ContentUnavailableView`), and `ExplorerCourseDetailView`.

## Component Tree
```
CourseExplorerView (NavigationStack)
 ├── categoryFilterBar (ScrollView(.horizontal) -> HStack -> Category Buttons)
 ├── courseListSection (List -> NavigationLink -> CourseCardView)
 │    └── CourseCardView (ZStack -> VStack(category, title, subtitle) + Status Capsule)
 ├── emptyStateView (ContentUnavailableView)
 └── ExplorerCourseDetailView (ScrollView -> VStack)
```
