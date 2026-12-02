#if canImport(XCTest)
import XCTest

private final class MockHTTPTransport: HTTPDataTransport {
    var result: Result<(Data, URLResponse), Error>

    init(result: Result<(Data, URLResponse), Error>) {
        self.result = result
    }

    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        try result.get()
    }
}

final class DirectoryServiceTests: XCTestCase {
    private let sampleURL = URL(string: "https://jsonplaceholder.typicode.com/users")!

    func testFetchUsersDecodesValidPayload() async throws {
        let json = """
        [
          {
            "id": 1,
            "name": "Leanne Graham",
            "username": "Bret",
            "email": "Sincere@april.biz",
            "phone": "1-770-736-8031",
            "website": "hildegard.org",
            "address": { "street": "Kulas Light", "suite": "Apt. 556", "city": "Gwenborough", "zipcode": "92998-3874" },
            "company": { "name": "Romaguera-Crona", "catchPhrase": "Multi-layered client-server neural-net" }
          }
        ]
        """.data(using: .utf8)!

        let response = HTTPURLResponse(url: sampleURL, statusCode: 200, httpVersion: nil, headerFields: nil)!
        let service = UserDirectoryService(transport: MockHTTPTransport(result: .success((json, response))))

        let users = try await service.fetchUsers()
        XCTAssertEqual(users.count, 1)
        XCTAssertEqual(users.first?.name, "Leanne Graham")
    }

    func testFetchUsersRejectsInvalidURL() async {
        let service = UserDirectoryService(baseURLString: "not a valid url")
        do {
            _ = try await service.fetchUsers()
            XCTFail("Expected invalidURL error")
        } catch let error as DirectoryNetworkError {
            XCTAssertEqual(error, .invalidURL)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testFetchUsersHandlesNonSuccessHTTPStatus() async {
        let response = HTTPURLResponse(url: sampleURL, statusCode: 404, httpVersion: nil, headerFields: nil)!
        let service = UserDirectoryService(transport: MockHTTPTransport(result: .success((Data(), response))))

        do {
            _ = try await service.fetchUsers()
            XCTFail("Expected httpStatus(404)")
        } catch let error as DirectoryNetworkError {
            XCTAssertEqual(error, .httpStatus(404))
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testFetchUsersHandlesDecodingFailure() async {
        let badJSON = Data("{\"unexpected\": true}".utf8)
        let response = HTTPURLResponse(url: sampleURL, statusCode: 200, httpVersion: nil, headerFields: nil)!
        let service = UserDirectoryService(transport: MockHTTPTransport(result: .success((badJSON, response))))

        do {
            _ = try await service.fetchUsers()
            XCTFail("Expected decodingFailed")
        } catch let error as DirectoryNetworkError {
            XCTAssertEqual(error, .decodingFailed)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testFetchUsersHandlesEmptyArray() async {
        let emptyJSON = Data("[]".utf8)
        let response = HTTPURLResponse(url: sampleURL, statusCode: 200, httpVersion: nil, headerFields: nil)!
        let service = UserDirectoryService(transport: MockHTTPTransport(result: .success((emptyJSON, response))))

        do {
            _ = try await service.fetchUsers()
            XCTFail("Expected emptyResults")
        } catch let error as DirectoryNetworkError {
            XCTAssertEqual(error, .emptyResults)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testFetchUsersWrapsTransportFailure() async {
        let transportError = URLError(.notConnectedToInternet)
        let service = UserDirectoryService(transport: MockHTTPTransport(result: .failure(transportError)))

        do {
            _ = try await service.fetchUsers()
            XCTFail("Expected networkFailure")
        } catch let error as DirectoryNetworkError {
            if case .networkFailure = error {
                XCTAssertTrue(true)
            } else {
                XCTFail("Expected networkFailure, got \(error)")
            }
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }
}
#endif
