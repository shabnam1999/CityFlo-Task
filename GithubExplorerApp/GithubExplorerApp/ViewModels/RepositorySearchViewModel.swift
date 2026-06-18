//
//  RepositorySearchViewModel.swift
//  GithubExplorerApp
//
//  Created by Shabnam on 18/06/26.
//

import Foundation

@MainActor
public final class RepositorySearchViewModel: ObservableObject {
    @Published public var searchText: String = "" {
        didSet {
            if searchText != oldValue {
                debounceSearch()
            }
        }
    }
    
    @Published public private(set) var repositories: [Repository] = []
    @Published public private(set) var isLoading: Bool = false
    @Published public private(set) var isLoadingMore: Bool = false
    @Published public private(set) var errorMessage: String? = nil
    @Published public private(set) var hasMorePages: Bool = false
    @Published public private(set) var recentSearches: [String] = []

    private let apiClient: GitHubAPIClient
    private var currentPage: Int = 1
    private let perPage: Int = 30
    private var searchTask: Task<Void, Never>? = nil
    private let recentSearchesKey = "recent_searches"
    private var lastQuery: String = ""

    public init(apiClient: GitHubAPIClient = GitHubAPIClient()) {
        self.apiClient = apiClient
        self.recentSearches = UserDefaults.standard.stringArray(forKey: recentSearchesKey) ?? []
    }

    /// Debounces the search text input using Swift Concurrency
    private func debounceSearch() {
        searchTask?.cancel()
        
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else {
            self.repositories = []
            self.errorMessage = nil
            self.hasMorePages = false
            self.currentPage = 1
            return
        }

        searchTask = Task {
            // Wait for 500 milliseconds (0.5 seconds)
            do {
                try await Task.sleep(nanoseconds: 500_000_000)
                guard !Task.isCancelled else { return }
                await performSearch(query: query)
            } catch {
                // Task was cancelled, do nothing
            }
        }
    }

    /// Performs a fresh search from page 1
    public func performSearch(query: String) async {
//        searchTask?.cancel()
        
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedQuery.isEmpty else { return }

        // Store the query for pagination
        lastQuery = trimmedQuery
        saveSearchQuery(trimmedQuery)

        errorMessage = nil
        isLoading = true
        currentPage = 1

        do {
            let endpoint = Endpoint.searchRepositories(query: trimmedQuery, page: currentPage, perPage: perPage)
            let result: SearchResult<Repository> = try await apiClient.sendRequest(to: endpoint)
            
            guard !Task.isCancelled else { return }
            
            self.repositories = result.items
            self.hasMorePages = result.items.count == perPage && self.repositories.count < result.totalCount
            self.isLoading = false
        } catch {
            guard !Task.isCancelled else { return }
            
            self.repositories = []
            self.hasMorePages = false
            self.errorMessage = error.localizedDescription
            self.isLoading = false
        }
    }

    /// Loads the next page of results
    public func loadNextPage() async {
        let query = lastQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty, !isLoading, !isLoadingMore, hasMorePages else { return }

        isLoadingMore = true
        errorMessage = nil
        let nextPage = currentPage + 1

        do {
            let endpoint = Endpoint.searchRepositories(query: query, page: nextPage, perPage: perPage)
            let result: SearchResult<Repository> = try await apiClient.sendRequest(to: endpoint)
            
            guard !Task.isCancelled else { return }
            
            self.repositories.append(contentsOf: result.items)
            self.currentPage = nextPage
            self.hasMorePages = result.items.count == perPage && self.repositories.count < result.totalCount
            self.isLoadingMore = false
        } catch {
            guard !Task.isCancelled else { return }
            
            self.errorMessage = error.localizedDescription
            self.isLoadingMore = false
        }
    }

    /// Retries the current query (useful for error states)
    public func retrySearch() async {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !query.isEmpty {
            await performSearch(query: query)
        }
    }

    // MARK: - Recent Searches Persistence

    private func saveSearchQuery(_ query: String) {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        var current = recentSearches
        if let index = current.firstIndex(of: trimmed) {
            current.remove(at: index)
        }
        current.insert(trimmed, at: 0)
        
        // Limit recent searches to top 10 queries
        if current.count > 10 {
            current = Array(current.prefix(10))
        }

        recentSearches = current
        UserDefaults.standard.set(current, forKey: recentSearchesKey)
    }

    public func clearRecentSearches() {
        recentSearches = []
        UserDefaults.standard.removeObject(forKey: recentSearchesKey)
    }
}
