import Foundation

enum DirectoryNetworkError: Error, Equatable, LocalizedError {
    case invalidURL
    case httpStatus(Int)
    case decodingFailed
    case emptyResults
    case networkFailure(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The API endpoint URL is invalid."
        case .httpStatus(let code):
            return "Server returned an unexpected HTTP status (\(code))."
        case .decodingFailed:
            return "Unable to decode directory data from the server response."
        case .emptyResults:
            return "No directory entries were returned by the server."
        case .networkFailure(let details):
            return "Network request failed: \(details)"
        }
    }
}

protocol HTTPDataTransport {
    func data(for request: URLRequest) async throws -> (Data, URLResponse)
}

extension URLSession: HTTPDataTransport {}

protocol UserDirectoryServicing {
    func fetchUsers(query: String?) async throws -> [DirectoryUser]
}

final class UserDirectoryService: UserDirectoryServicing {
    private let baseURLString: String
    private let transport: HTTPDataTransport
    private let decoder: JSONDecoder

    init(
        baseURLString: String = "https://jsonplaceholder.typicode.com/users",
        transport: HTTPDataTransport = URLSession.shared,
        decoder: JSONDecoder = JSONDecoder()
    ) {
        self.baseURLString = baseURLString
        self.transport = transport
        self.decoder = decoder
    }

    func fetchUsers(query: String? = nil) async throws -> [DirectoryUser] {
        guard var components = URLComponents(string: baseURLString),
              components.scheme != nil,
              components.host != nil else {
            throw DirectoryNetworkError.invalidURL
        }

        if let query, !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            components.queryItems = [URLQueryItem(name: "q", value: query)]
        }

        guard let url = components.url else {
            throw DirectoryNetworkError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 15
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await transport.data(for: request)
        } catch {
            throw DirectoryNetworkError.networkFailure(error.localizedDescription)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw DirectoryNetworkError.networkFailure("Missing HTTP response.")
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw DirectoryNetworkError.httpStatus(httpResponse.statusCode)
        }

        let users: [DirectoryUser]
        do {
            users = try decoder.decode([DirectoryUser].self, from: data)
        } catch {
            throw DirectoryNetworkError.decodingFailed
        }

        guard !users.isEmpty else {
            throw DirectoryNetworkError.emptyResults
        }

        return users
    }
}
