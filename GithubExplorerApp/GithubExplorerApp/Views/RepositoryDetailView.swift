//
//  RepositoryDetailView.swift
//  GithubExplorerApp
//
//  Created by Shabnam on 18/06/26.
//

import SwiftUI

public struct RepositoryDetailView: View {
    public let repository: Repository

    public init(repository: Repository) {
        self.repository = repository
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                
                // Header card
                VStack(spacing: 16) {
                    CachedAsyncImage(url: URL(string: repository.owner.avatarUrl)) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Color.gray.opacity(0.2)
                    }
                    .frame(width: 100, height: 100)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.primary.opacity(0.1), lineWidth: 2))
                    .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: 6)
                    
                    VStack(spacing: 4) {
                        Text(repository.name)
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                            .multilineTextAlignment(.center)
                            .accessibilityIdentifier("detailRepoName")
                        
                        Text(repository.owner.login)
                            .font(.headline)
                            .foregroundColor(.secondary)
                            .accessibilityIdentifier("detailRepoOwner")
                    }
                    
                    if let language = repository.language {
                        Text(language)
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 6)
                            .background(languageColor(for: language))
                            .clipShape(Capsule())
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(24)
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(Color(uiColor: .secondarySystemGroupedBackground))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.primary.opacity(0.06), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.02), radius: 12, x: 0, y: 4)
                
                // Stats Card Grid
                VStack(alignment: .leading, spacing: 16) {
                    Text("Repository Stats")
                        .font(.headline)
                        .padding(.horizontal, 4)
                    
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        statCell(
                            title: "Stars",
                            value: "\(repository.stargazersCount)",
                            systemImage: "star.fill",
                            color: .yellow
                        )
                        
                        statCell(
                            title: "Forks",
                            value: "\(repository.forksCount)",
                            systemImage: "tuningfork",
                            color: .blue
                        )
                        
                        statCell(
                            title: "Watchers",
                            value: "\(repository.watchersCount)",
                            systemImage: "eye.fill",
                            color: .green
                        )
                        
                        statCell(
                            title: "Open Issues",
                            value: "\(repository.openIssuesCount)",
                            systemImage: "exclamationmark.circle.fill",
                            color: .red
                        )
                    }
                }
                
                // Description Section
                VStack(alignment: .leading, spacing: 12) {
                    Text("Description")
                        .font(.headline)
                    
                    if let desc = repository.description, !desc.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Text(desc)
                            .font(.body)
                            .foregroundColor(.primary.opacity(0.8))
                            .lineSpacing(4)
                            .accessibilityIdentifier("detailRepoDescription")
                    } else {
                        Text("No description provided.")
                            .font(.body)
                            .italic()
                            .foregroundColor(.secondary)
                    }
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(uiColor: .secondarySystemGroupedBackground))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.primary.opacity(0.06), lineWidth: 1)
                )
                
                // Open in browser button
                if let url = URL(string: repository.htmlUrl) {
                    Link(destination: url) {
                        HStack {
                            Image(systemName: "safari.fill")
                            Text("Open in GitHub")
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(12)
                    }
                    .accessibilityIdentifier("openInGitHubLink")
                    .padding(.top, 8)
                }
            }
            .padding(16)
        }
        .navigationTitle(repository.name)
        .navigationBarTitleDisplayMode(.inline)
        .background(Color(.systemGroupedBackground))
    }

    // MARK: - Components

    private func statCell(title: String, value: String, systemImage: String, color: Color) -> some View {
        HStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.title2)
                .foregroundColor(color)
                .frame(width: 32, height: 32)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.headline)
                    .foregroundColor(.primary)
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(uiColor: .secondarySystemGroupedBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.primary.opacity(0.06), lineWidth: 1)
        )
    }

    private func languageColor(for language: String) -> Color {
        switch language.lowercased() {
        case "swift": return .orange
        case "javascript", "js": return .yellow
        case "typescript", "ts": return .blue
        case "python": return .cyan
        case "ruby": return .red
        case "go": return .teal
        case "java": return .brown
        case "c++", "cpp": return .purple
        case "html", "css": return .pink
        default: return .gray
        }
    }
}
