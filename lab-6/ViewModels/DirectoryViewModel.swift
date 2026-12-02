import Foundation
import SwiftUI

enum DirectoryViewState: Equatable {
    case idle
    case loading
    case loaded([DirectoryUser])
    case empty
    case error(String)
}

@MainActor
final class DirectoryViewModel: ObservableObject {
    @Published private(set) var state: DirectoryViewState = .idle
    @Published var searchText: String = ""

    private let service: UserDirectoryServicing
    private var allUsers: [DirectoryUser] = []
    private var debounceTask: Task<Void, Never>?

    init(service: UserDirectoryServicing = UserDirectoryService()) {
        self.service = service
    }

    var displayedUsers: [DirectoryUser] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return allUsers }
        return allUsers.filter {
            $0.name.localizedCaseInsensitiveContains(query) ||
            $0.email.localizedCaseInsensitiveContains(query) ||
            $0.company.name.localizedCaseInsensitiveContains(query)
        }
    }

    func loadDirectory() async {
        state = .loading
        do {
            let users = try await service.fetchUsers(query: nil)
            allUsers = users
            state = .loaded(users)
        } catch let error as DirectoryNetworkError {
            if error == .emptyResults {
                allUsers = []
                state = .empty
            } else {
                state = .error(error.localizedDescription)
            }
        } catch {
            state = .error(error.localizedDescription)
        }
    }

    /// Extension: Debounces search updates so rapid keystrokes do not trigger redundant network calls.
    func onSearchChanged(_ newValue: String) {
        searchText = newValue
        debounceTask?.cancel()
        debounceTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 300_000_000)
            guard !Task.isCancelled, let self else { return }
            if case .loaded = self.state {
                // Re-evaluated via displayedUsers without hitting the server on every keystroke.
                self.objectWillChange.send()
            }
        }
    }
}
