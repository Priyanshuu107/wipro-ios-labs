import SwiftUI

enum CourseStatus: String {
    case enrolled = "Enrolled"
    case upcoming = "Upcoming"
    case completed = "Completed"

    var badgeColor: Color {
        switch self {
        case .enrolled: return .blue
        case .upcoming: return .orange
        case .completed: return .green
        }
    }
}

struct ExplorerCourse: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let category: String
    let status: CourseStatus
    let hours: Int
    let overview: String
}

/// Extension: Reusable course-card component with configurable title, subtitle, and status.
struct CourseCardView: View {
    let title: String
    let subtitle: String
    let category: String
    let status: CourseStatus

    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack(alignment: .leading, spacing: 8) {
                Text(category.uppercased())
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)

                Text(title)
                    .font(.headline)
                    .foregroundStyle(.primary)

                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            Text(status.rawValue)
                .font(.caption2.bold())
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(status.badgeColor.opacity(0.18))
                .foregroundStyle(status.badgeColor)
                .clipShape(Capsule())
                .padding(12)
        }
    }
}

struct CourseExplorerView: View {
    @State private var courses: [ExplorerCourse] = ExplorerCourse.samples
    @State private var selectedCategory: String = "All"

    private var categories: [String] {
        ["All"] + Array(Set(courses.map(\.category))).sorted()
    }

    private var filteredCourses: [ExplorerCourse] {
        guard selectedCategory != "All" else { return courses }
        return courses.filter { $0.category == selectedCategory }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                categoryFilterBar

                if filteredCourses.isEmpty {
                    emptyStateView
                } else {
                    courseListSection
                }
            }
            .navigationTitle("Course Explorer")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(courses.isEmpty ? "Load Sample" : "Clear") {
                        courses = courses.isEmpty ? ExplorerCourse.samples : []
                    }
                }
            }
        }
    }

    private var categoryFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(categories, id: \.self) { category in
                    Button(category) {
                        selectedCategory = category
                    }
                    .buttonStyle(.bordered)
                    .tint(selectedCategory == category ? .accentColor : .secondary)
                }
            }
            .padding(.horizontal)
        }
    }

    private var courseListSection: some View {
        List(filteredCourses) { course in
            NavigationLink(value: course) {
                CourseCardView(
                    title: course.title,
                    subtitle: course.subtitle,
                    category: course.category,
                    status: course.status
                )
            }
            .listRowSeparator(.hidden)
        }
        .listStyle(.plain)
        .navigationDestination(for: ExplorerCourse.self) { course in
            ExplorerCourseDetailView(course: course)
        }
    }

    private var emptyStateView: some View {
        ContentUnavailableView(
            "No Courses Available",
            systemImage: "books.vertical",
            description: Text("Tap 'Load Sample' in the toolbar to restore courses.")
        )
        .frame(maxHeight: .infinity)
    }
}

struct ExplorerCourseDetailView: View {
    let course: ExplorerCourse

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(course.category)
                    .font(.subheadline.bold())
                    .foregroundStyle(.blue)
                Text(course.title)
                    .font(.title.bold())
                Text("\(course.hours) hours • \(course.status.rawValue)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Divider()
                Text(course.overview)
                    .font(.body)
            }
            .padding()
        }
        .navigationTitle(course.id)
    }
}

extension ExplorerCourse {
    static let samples: [ExplorerCourse] = [
        ExplorerCourse(
            id: "IOS-801",
            title: "SwiftUI Composition",
            subtitle: "Build clean views from small reusable subviews.",
            category: "SwiftUI",
            status: .enrolled,
            hours: 10,
            overview: "Covers VStack, HStack, ZStack, ScrollView, List, and extracted subviews."
        ),
        ExplorerCourse(
            id: "IOS-802",
            title: "Auto Layout & UIKit",
            subtitle: "Master adaptive constraints and view hierarchies.",
            category: "UIKit",
            status: .completed,
            hours: 15,
            overview: "Covers UITableView, navigation controllers, and Dynamic Type."
        ),
        ExplorerCourse(
            id: "IOS-803",
            title: "Structured Concurrency",
            subtitle: "async/await, TaskGroup, and actor isolation.",
            category: "Concurrency",
            status: .upcoming,
            hours: 16,
            overview: "Teaches safe concurrent fetching and data-race elimination."
        )
    ]
}

#Preview {
    CourseExplorerView()
}
