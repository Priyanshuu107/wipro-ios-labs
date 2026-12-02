import Foundation
import SwiftUI

struct CourseItem: Identifiable, Equatable {
    let id: String
    let title: String
    let durationHours: Int
}

enum CourseLoadState: Equatable {
    case idle
    case loading
    case loaded([CourseItem])
    case empty
    case failed(String)
}

enum CourseServiceError: LocalizedError {
    case simulatedServerFailure

    var errorDescription: String? {
        switch self {
        case .simulatedServerFailure:
            return "Unable to reach the course catalog server."
        }
    }
}

enum FetchScenario: String, CaseIterable, Identifiable {
    case success = "Success"
    case empty = "Empty"
    case failure = "Failure"

    var id: String { rawValue }
}

struct CourseCatalogService {
    /// Declaring an `async throws` function defines *what* work can suspend;
    /// it does NOT start running until awaited inside a `Task` (or another async context).
    func fetchCourses(scenario: FetchScenario) async throws -> [CourseItem] {
        // Simulates network latency in 3 chunks while cooperating with cancellation.
        for _ in 0..<3 {
            try Task.checkCancellation()
            try await Task.sleep(nanoseconds: 500_000_000)
        }
        try Task.checkCancellation()

        switch scenario {
        case .success:
            return [
                CourseItem(id: "IOS-501", title: "Swift Concurrency", durationHours: 16),
                CourseItem(id: "IOS-502", title: "Networking & Codable", durationHours: 12),
                CourseItem(id: "IOS-503", title: "SwiftUI Navigation", durationHours: 18)
            ]
        case .empty:
            return []
        case .failure:
            throw CourseServiceError.simulatedServerFailure
        }
    }
}

@MainActor
final class CourseAsyncViewModel: ObservableObject {
    @Published private(set) var state: CourseLoadState = .idle
    @Published var selectedScenario: FetchScenario = .success

    private let service = CourseCatalogService()
    private var activeTask: Task<Void, Never>?

    func loadCourses() {
        activeTask?.cancel()
        state = .loading

        let scenario = selectedScenario
        activeTask = Task {
            do {
                let items = try await service.fetchCourses(scenario: scenario)
                try Task.checkCancellation()
                state = items.isEmpty ? .empty : .loaded(items)
            } catch is CancellationError {
                state = .failed("Request was cancelled.")
            } catch {
                state = .failed(error.localizedDescription)
            }
        }
    }

    func cancelLoading() {
        activeTask?.cancel()
        activeTask = nil
    }
}

struct AsyncCoursesView: View {
    @StateObject private var viewModel = CourseAsyncViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Picker("Scenario", selection: $viewModel.selectedScenario) {
                    ForEach(FetchScenario.allCases) { scenario in
                        Text(scenario.rawValue).tag(scenario)
                    }
                }
                .pickerStyle(.segmented)

                HStack(spacing: 12) {
                    Button("Fetch Courses") {
                        viewModel.loadCourses()
                    }
                    .buttonStyle(.borderedProminent)

                    Button("Cancel", role: .destructive) {
                        viewModel.cancelLoading()
                    }
                    .buttonStyle(.bordered)
                    .disabled(viewModel.state != .loading)
                }

                Group {
                    switch viewModel.state {
                    case .idle:
                        ContentUnavailableView("Ready", systemImage: "arrow.down.circle", description: Text("Tap Fetch Courses to start."))
                    case .loading:
                        ProgressView("Fetching courses...")
                            .frame(maxHeight: .infinity)
                    case .loaded(let courses):
                        List(courses) { course in
                            VStack(alignment: .leading) {
                                Text(course.title).font(.headline)
                                Text("\(course.id) • \(course.durationHours) hrs").font(.caption).foregroundStyle(.secondary)
                            }
                        }
                        .listStyle(.plain)
                    case .empty:
                        ContentUnavailableView("No Courses Found", systemImage: "tray", description: Text("The catalog returned an empty list."))
                    case .failed(let message):
                        VStack(spacing: 12) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.largeTitle)
                                .foregroundStyle(.orange)
                            Text(message)
                                .multilineTextAlignment(.center)
                            Button("Retry") {
                                viewModel.loadCourses()
                            }
                            .buttonStyle(.borderedProminent)
                        }
                        .frame(maxHeight: .infinity)
                    }
                }
            }
            .padding()
            .navigationTitle("Lab 5B: async/await")
        }
    }
}
