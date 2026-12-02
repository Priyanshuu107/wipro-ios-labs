# Lab 6: Build a Network-Driven Directory

## API Endpoint
- `GET https://jsonplaceholder.typicode.com/users` (public classroom-approved test endpoint; no API key required)

## Files
- [Models/DirectoryUser.swift](Models/DirectoryUser.swift) — `Codable` models (`DirectoryUser`, `Address`, `Company`).
- [Networking/UserDirectoryService.swift](Networking/UserDirectoryService.swift) — `URLComponents` / `URLRequest` / `URLSession` networking separated from UI via `HTTPDataTransport`.
- [ViewModels/DirectoryViewModel.swift](ViewModels/DirectoryViewModel.swift) — Manages `idle`, `loading`, `loaded`, `empty`, and `error` states plus debounced search.
- [Views/DirectoryViews.swift](Views/DirectoryViews.swift) — `DirectoryListView` with loading/empty/retry states, `.searchable`, and `DirectoryDetailView`.
- [Tests/DirectoryServiceTests.swift](Tests/DirectoryServiceTests.swift) — 6 unit test cases using a mocked `HTTPDataTransport`.

## Avoiding Too Many Search Requests (Extension)
1. **Debouncing**: Cancel any pending `Task` and wait ~300 ms (`Task.sleep`) before issuing a search query so rapid typing triggers at most one request after the user pauses.
2. **Client-Side Filtering**: When the dataset is small (like a 10–100 user directory), fetch once and filter in memory (`displayedUsers`) without extra network calls.
3. **Request Deduplication / Cancellation**: Cancel in-flight requests when a newer query supersedes an older one.

## Faculty Review Questions
- **What is the role of `URLSession`?** `URLSession` coordinates HTTP/HTTPS network data tasks, caching, timeouts, TLS, and response delivery asynchronously without blocking the main thread.
- **Why use `Codable` instead of manually reading dictionary keys?** `Codable` generates type-safe parsing at compile time, eliminates stringly-typed `[String: Any]` casting, catches schema mismatches cleanly, and requires far less boilerplate.
- **What should the app do when the server returns HTTP 404 or 500?** Surface a clear non-crashing error state (`DirectoryNetworkError.httpStatus(code)`), explain to the user that the resource/server is unavailable, and offer a Retry action.
- **How would you avoid exposing API keys in a mobile app?** Never hard-code secrets in client source code or git; route privileged third-party calls through a backend proxy you control, or use short-lived user session tokens stored in the iOS Keychain.
- **How would you test decoding without depending on a live API?** Inject a protocol-backed transport (`HTTPDataTransport` / `URLProtocol` stub) returning deterministic JSON fixtures, as implemented in [DirectoryServiceTests.swift](Tests/DirectoryServiceTests.swift).
