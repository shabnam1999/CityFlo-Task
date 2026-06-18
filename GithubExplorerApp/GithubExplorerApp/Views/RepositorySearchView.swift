//
//  RepositorySearchView.swift
//  GithubExplorerApp
//
//  Created by Shabnam on 18/06/26.
//

import SwiftUI

public struct RepositorySearchView: View {
    @StateObject private var viewModel = RepositorySearchViewModel()

    public init() {}

    public var body: some View {
        VStack(spacing: 0) {
            // Search Bar Input
            HStack {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                    
                    TextField("Search GitHub repositories...", text: $viewModel.searchText)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .accessibilityIdentifier("searchTextField")
                    
                    if !viewModel.searchText.isEmpty {
                        Button(action: {
                            viewModel.searchText = ""
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .padding(10)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(12)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            
            // Content
            ZStack {
                if viewModel.isLoading && viewModel.repositories.isEmpty {
                    VStack{
                        Spacer()
                        ProgressView("Searching repositories...")
                            .accessibilityIdentifier("loadingIndicator")
                        Spacer()
                    }
                } else if let errorMessage = viewModel.errorMessage, viewModel.repositories.isEmpty {
                    ErrorView(message: errorMessage) {
                        Task {
                            await viewModel.retrySearch()
                        }
                    }
                    .accessibilityIdentifier("errorView")
                } else if viewModel.searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    if viewModel.recentSearches.isEmpty {
                        EmptyStateView(
                            systemImageName: "magnifyingglass",
                            title: "Explore GitHub",
                            subtitle: "Start typing to search for repositories by name, owner, or topics."
                        )
                        .accessibilityIdentifier("initialEmptyState")
                    } else {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Recent Searches")
                                    .font(.headline)
                                    .foregroundColor(.secondary)
                                Spacer()
                                Button(action: {
                                    viewModel.clearRecentSearches()
                                }) {
                                    Text("Clear All")
                                        .font(.subheadline)
                                        .foregroundColor(.blue)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 16)
                            
                            List {
                                ForEach(viewModel.recentSearches, id: \.self) { search in
                                    Button(action: {
                                        viewModel.searchText = search
                                        Task {
                                            await viewModel.performSearch(query: search)
                                        }
                                    }) {
                                        HStack {
                                            Image(systemName: "clock.arrow.circlepath")
                                                .foregroundColor(.secondary)
                                            Text(search)
                                                .foregroundColor(.primary)
                                            Spacer()
                                            Image(systemName: "chevron.right")
                                                .font(.footnote)
                                                .foregroundColor(.secondary)
                                        }
                                        .padding(.vertical, 4)
                                    }
                                    .accessibilityIdentifier("recentSearchItem_\(search)")
                                }
                            }
                            .listStyle(.plain)
                        }
                        .background(Color(.systemGroupedBackground))
                        .accessibilityIdentifier("recentSearchesView")
                    }
                } else if viewModel.repositories.isEmpty {
                    EmptyStateView(
                        systemImageName: "folder.badge.questionmark",
                        title: "No Results",
                        subtitle: "We couldn't find any repositories matching \"\(viewModel.searchText)\"."
                    )
                    .accessibilityIdentifier("noResultsEmptyState")
                } else {
                    List {
                        ForEach(viewModel.repositories) { repo in
                            ZStack {
                                RepositoryRow(repository: repo)
                                    .equatable() // Optimization: prevents cell re-renders unless the data changes
                                
                                NavigationLink(destination: RepositoryDetailView(repository: repo)) {
                                    EmptyView()
                                }
                                .opacity(0) // Hides the default list navigation chevron to keep card design clean
                            }
                            .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                        }
                        
                        // Pagination & Footer View
                        if viewModel.hasMorePages {
                            ZStack {
                                if viewModel.isLoadingMore {
                                    HStack {
                                        Spacer()
                                        ProgressView()
                                            .accessibilityIdentifier("loadingMoreIndicator")
                                        Spacer()
                                    }
                                    .padding(.vertical, 16)
                                } else {
                                    Color.clear
                                        .frame(height: 20)
                                        .onAppear {
                                            Task {
                                                await viewModel.loadNextPage()
                                            }
                                        }
                                }
                            }
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                        }
                    }
                    .listStyle(.plain)
                    .refreshable {
                        await viewModel.performSearch(query: viewModel.searchText)
                    }
                    .accessibilityIdentifier("repositoriesList")
                }
            }
        }
        .navigationTitle("GitHub Explorer")
        .background(Color(.systemGroupedBackground))
    }
}
