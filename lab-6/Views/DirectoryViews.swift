import SwiftUI

struct DirectoryListView: View {
    @StateObject private var viewModel = DirectoryViewModel()

    var body: some View {
        NavigationStack {
            Group {
                switch viewModel.state {
                case .idle, .loading:
                    ProgressView("Loading directory...")
                case .empty:
                    ContentUnavailableView(
                        "No Directory Entries",
                        systemImage: "person.3",
                        description: Text("The endpoint returned no users.")
                    )
                case .error(let message):
                    VStack(spacing: 12) {
                        Image(systemName: "wifi.exclamationmark")
                            .font(.largeTitle)
                            .foregroundStyle(.red)
                        Text(message)
                            .multilineTextAlignment(.center)
                        Button("Retry") {
                            Task { await viewModel.loadDirectory() }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding()
                case .loaded:
                    let users = viewModel.displayedUsers
                    if users.isEmpty {
                        ContentUnavailableView.search(text: viewModel.searchText)
                    } else {
                        List(users) { user in
                            NavigationLink(value: user) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(user.name).font(.headline)
                                    Text(user.email).font(.subheadline).foregroundStyle(.secondary)
                                    Text(user.company.name).font(.caption).foregroundStyle(.blue)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Directory")
            .searchable(text: $viewModel.searchText, prompt: "Search name, email, company")
            .onChange(of: viewModel.searchText) { _, newValue in
                viewModel.onSearchChanged(newValue)
            }
            .navigationDestination(for: DirectoryUser.self) { user in
                DirectoryDetailView(user: user)
            }
            .task {
                if case .idle = viewModel.state {
                    await viewModel.loadDirectory()
                }
            }
        }
    }
}

struct DirectoryDetailView: View {
    let user: DirectoryUser

    var body: some View {
        Form {
            Section("Contact") {
                LabeledContent("Username", value: "@\(user.username)")
                LabeledContent("Email", value: user.email)
                LabeledContent("Phone", value: user.phone)
                LabeledContent("Website", value: user.website)
            }

            Section("Address") {
                Text("\(user.address.suite), \(user.address.street)")
                Text("\(user.address.city) - \(user.address.zipcode)")
            }

            Section("Company") {
                LabeledContent("Name", value: user.company.name)
                Text(user.company.catchPhrase)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle(user.name)
    }
}
