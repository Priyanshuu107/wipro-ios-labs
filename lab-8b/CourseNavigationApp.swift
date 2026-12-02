import SwiftUI

struct TopicRoute: Identifiable, Hashable {
    let id: String
    let title: String
    let summary: String
}

enum AppRoute: Hashable {
    case detail(TopicRoute)
    case search
}

@main
struct Lab8BNavigationApp: App {
    var body: some Scene {
        WindowGroup {
            TopicNavigationRootView()
        }
    }
}

struct TopicNavigationRootView: View {
    @State private var path: [AppRoute] = []

    private let topics: [TopicRoute] = [
        TopicRoute(id: "nav-stack", title: "NavigationStack", summary: "Value-driven navigation stack introduced in iOS 16."),
        TopicRoute(id: "window-group", title: "WindowGroup", summary: "Defines the primary scene container managed by the @main App."),
        TopicRoute(id: "deep-links", title: "Deep Links", summary: "Append routes directly onto NavigationPath or [AppRoute] to jump to a screen.")
    ]

    var body: some View {
        NavigationStack(path: $path) {
            List(topics) { topic in
                NavigationLink(value: AppRoute.detail(topic)) {
                    VStack(alignment: .leading) {
                        Text(topic.title).font(.headline)
                        Text(topic.summary).font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("SwiftUI Navigation")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        path.append(.search)
                    } label: {
                        Label("Search", systemImage: "magnifyingglass")
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Deep Link") {
                        if let target = topics.last {
                            path = [.detail(target)]
                        }
                    }
                }
            }
            .navigationDestination(for: AppRoute.self) { route in
                switch route {
                case .detail(let topic):
                    TopicDetailView(topic: topic) {
                        path.removeAll()
                    }
                case .search:
                    TopicSearchView(topics: topics) { selected in
                        path.append(.detail(selected))
                    }
                }
            }
            .onOpenURL { url in
                // Deep-link example: lab8b://topic/nav-stack
                let slug = url.lastPathComponent
                if let match = topics.first(where: { $0.id == slug }) {
                    path = [.detail(match)]
                }
            }
        }
    }
}

struct TopicDetailView: View {
    let topic: TopicRoute
    let popToRoot: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(topic.title)
                .font(.title.bold())
            Text(topic.summary)
                .font(.body)

            HStack(spacing: 12) {
                Button("Back") {
                    dismiss()
                }
                .buttonStyle(.bordered)

                Button("Pop to Root") {
                    popToRoot()
                }
                .buttonStyle(.borderedProminent)
            }
            Spacer()
        }
        .padding()
        .navigationTitle(topic.id)
    }
}

/// Extension: Dedicated search screen reachable via toolbar and pushing to detail.
struct TopicSearchView: View {
    let topics: [TopicRoute]
    let onSelect: (TopicRoute) -> Void
    @State private var query: String = ""

    private var matches: [TopicRoute] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return topics }
        return topics.filter { $0.title.localizedCaseInsensitiveContains(trimmed) }
    }

    var body: some View {
        List(matches) { topic in
            Button {
                onSelect(topic)
            } label: {
                Text(topic.title)
            }
        }
        .searchable(text: $query, prompt: "Filter topics")
        .navigationTitle("Search Topics")
    }
}
