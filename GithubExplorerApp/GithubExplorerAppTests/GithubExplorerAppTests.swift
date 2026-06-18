//
//  GithubExplorerAppTests.swift
//  GithubExplorerAppTests
//
//  Created by Shabnam on 18/06/26.
//

import XCTest
@testable import GithubExplorerApp

// MARK: - Mock URLProtocol

final class MockURLProtocol: URLProtocol {
    nonisolated(unsafe) static var requestHandler: (@Sendable (URLRequest) throws -> (HTTPURLResponse, Data?))?

    override class func canInit(with request: URLRequest) -> Bool {
        return true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        return request
    }

    override func startLoading() {
        guard let handler = MockURLProtocol.requestHandler else {
            XCTFail("Request handler not set")
            return
        }

        do {
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            if let data = data {
                client?.urlProtocol(self, didLoad: data)
            }
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}

// MARK: - Unit Tests

final class GithubExplorerAppTests: XCTestCase {
    private var session: URLSession!
    private var apiClient: GitHubAPIClient!

    override func setUpWithError() throws {
        try super.setUpWithError()
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MockURLProtocol.self]
        session = URLSession(configuration: configuration)
        apiClient = GitHubAPIClient(session: session)
    }

    override func tearDownWithError() throws {
        session = nil
        apiClient = nil
        MockURLProtocol.requestHandler = nil
        try super.tearDownWithError()
    }

    // MARK: - Mock Data Helpers

    private func makeMockOwner() -> Owner {
        Owner(id: 1, login: "apple", avatarUrl: "https://apple.com/avatar.png", htmlUrl: "https://github.com/apple")
    }

    private func makeMockRepository(id: Int, name: String) -> Repository {
        Repository(
            id: id,
            name: name,
            fullName: "apple/\(name)",
            description: "A cool repository",
            owner: makeMockOwner(),
            stargazersCount: 100,
            forksCount: 20,
            watchersCount: 100,
            openIssuesCount: 5,
            language: "Swift",
            htmlUrl: "https://github.com/apple/\(name)"
        )
    }

    // MARK: - API Client Tests

    func testSendRequest_Success() async throws {
        // Given
        let mockRepo = makeMockRepository(id: 123, name: "swift")
        let searchResult = SearchResult(totalCount: 1, items: [mockRepo])
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        let mockData = try encoder.encode(searchResult)

        MockURLProtocol.requestHandler = { request in
            let url = request.url!
            let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil)!
            return (response, mockData)
        }

        // When
        let endpoint = Endpoint.searchRepositories(query: "swift", page: 1, perPage: 30)
        let result: SearchResult<Repository> = try await apiClient.sendRequest(to: endpoint)

        // Then
        XCTAssertEqual(result.totalCount, 1)
        XCTAssertEqual(result.items.count, 1)
        XCTAssertEqual(result.items.first?.name, "swift")
        XCTAssertEqual(result.items.first?.id, 123)
    }

    func testSendRequest_RateLimitExceeded() async {
        // Given
        MockURLProtocol.requestHandler = { request in
            let url = request.url!
            let response = HTTPURLResponse(url: url, statusCode: 403, httpVersion: nil, headerFields: nil)!
            return (response, nil)
        }

        // When/Then
        let endpoint = Endpoint.searchRepositories(query: "swift", page: 1, perPage: 30)
        do {
            let _: SearchResult<Repository> = try await apiClient.sendRequest(to: endpoint)
            XCTFail("Should have thrown rateLimitExceeded error")
        } catch let error as APIError {
            if case .rateLimitExceeded = error {
                XCTAssertEqual(error.localizedDescription, "GitHub API rate limit exceeded. Please wait a bit before requesting again.")
            } else {
                XCTFail("Expected rateLimitExceeded but got \(error)")
            }
        } catch {
            XCTFail("Expected APIError but got \(error)")
        }
    }

    func testSendRequest_DecodingFailed() async throws {
        // Given
        let invalidJsonData = "{\"invalid_key\": \"value\"}".data(using: .utf8)!
        MockURLProtocol.requestHandler = { request in
            let url = request.url!
            let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil)!
            return (response, invalidJsonData)
        }

        // When/Then
        let endpoint = Endpoint.searchRepositories(query: "swift", page: 1, perPage: 30)
        do {
            let _: SearchResult<Repository> = try await apiClient.sendRequest(to: endpoint)
            XCTFail("Should have thrown decodingFailed error")
        } catch let error as APIError {
            if case .decodingFailed = error {
                XCTAssertTrue(error.localizedDescription.contains("Failed to parse the server response"))
            } else {
                XCTFail("Expected decodingFailed but got \(error)")
            }
        } catch {
            XCTFail("Expected APIError but got \(error)")
        }
    }

    // MARK: - ViewModel Tests

    @MainActor
    func testViewModel_InitialState() {
        let viewModel = RepositorySearchViewModel(apiClient: apiClient)
        
        XCTAssertTrue(viewModel.searchText.isEmpty)
        XCTAssertTrue(viewModel.repositories.isEmpty)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertFalse(viewModel.isLoadingMore)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.hasMorePages)
    }

    @MainActor
    func testViewModel_SearchSuccess() async throws {
        // Given
        let mockRepo1 = makeMockRepository(id: 1, name: "swift-ui")
        let searchResult = SearchResult(totalCount: 1, items: [mockRepo1])
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        let mockData = try encoder.encode(searchResult)

        MockURLProtocol.requestHandler = { request in
            let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
            return (response, mockData)
        }

        let viewModel = RepositorySearchViewModel(apiClient: apiClient)

        // When
        await viewModel.performSearch(query: "swift-ui")

        // Then
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertEqual(viewModel.repositories.count, 1)
        XCTAssertEqual(viewModel.repositories.first?.name, "swift-ui")
        XCTAssertNil(viewModel.errorMessage)
    }

  
    @MainActor
    func testViewModel_SearchHistorySavedAndCleared() async throws {
        // Given
        let mockRepo = makeMockRepository(id: 1, name: "swift")
        let searchResult = SearchResult(totalCount: 1, items: [mockRepo])
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        let mockData = try encoder.encode(searchResult)

        MockURLProtocol.requestHandler = { request in
            let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
            return (response, mockData)
        }

        let viewModel = RepositorySearchViewModel(apiClient: apiClient)
        viewModel.clearRecentSearches() // Start fresh
        
        XCTAssertTrue(viewModel.recentSearches.isEmpty)

        // When - Perform search for "swift"
        await viewModel.performSearch(query: "swift")

        // Then - Verify "swift" is in recent searches
        XCTAssertEqual(viewModel.recentSearches, ["swift"])

        // When - Perform search for "swiftui"
        await viewModel.performSearch(query: "swiftui")

        // Then - Verify order ("swiftui" first, then "swift")
        XCTAssertEqual(viewModel.recentSearches, ["swiftui", "swift"])

        // When - Perform search for "swift" again (duplicate test)
        await viewModel.performSearch(query: "swift")

        // Then - Verify duplicate moved to front, list is unique
        XCTAssertEqual(viewModel.recentSearches, ["swift", "swiftui"])

        // When - Clear Searches
        viewModel.clearRecentSearches()

        // Then - Verify history is empty
        XCTAssertTrue(viewModel.recentSearches.isEmpty)
    }
}
