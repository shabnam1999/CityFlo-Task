//
//  RepositoryRow.swift
//  GithubExplorerApp
//
//  Created by Shabnam on 18/06/26.
//

import SwiftUI

public struct RepositoryRow: View, Equatable {
    public let repository: Repository

    public static nonisolated func == (lhs: RepositoryRow, rhs: RepositoryRow) -> Bool {
        lhs.repository.id == rhs.repository.id &&
        lhs.repository.name == rhs.repository.name &&
        lhs.repository.fullName == rhs.repository.fullName &&
        lhs.repository.description == rhs.repository.description &&
        lhs.repository.stargazersCount == rhs.repository.stargazersCount &&
        lhs.repository.forksCount == rhs.repository.forksCount &&
        lhs.repository.language == rhs.repository.language &&
        lhs.repository.owner.avatarUrl == rhs.repository.owner.avatarUrl
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header Row (Avatar + Repository Name)
            HStack(spacing: 12) {
                CachedAsyncImage(url: URL(string: repository.owner.avatarUrl)) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color.gray.opacity(0.2)
                }
                .frame(width: 40, height: 40)
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.primary.opacity(0.1), lineWidth: 1))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(repository.name)
                        .font(.headline)
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    
                    Text(repository.owner.login)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
                
                Spacer()
                
                // Language badge
                if let language = repository.language {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(languageColor(for: language))
                            .frame(width: 8, height: 8)
                        Text(language)
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.primary.opacity(0.05))
                    .cornerRadius(12)
                }
            }
            
            // Description
            if let description = repository.description, !description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text(description)
                    .font(.subheadline)
                    .foregroundColor(.primary.opacity(0.8))
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            
            // Stats Row
            HStack(spacing: 20) {
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                    Text(formatNumber(repository.stargazersCount))
                }
                
                HStack(spacing: 4) {
                    Image(systemName: "tuningfork")
                        .foregroundColor(.blue)
                        .rotationEffect(.degrees(-90))
                    Text(formatNumber(repository.forksCount))
                }
                
                HStack(spacing: 4) {
                    Image(systemName: "eye.fill")
                        .foregroundColor(.green)
                    Text(formatNumber(repository.watchersCount))
                }
                
                Spacer()
            }
            .font(.caption)
            .foregroundColor(.secondary)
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
        .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 4)
    }

    // MARK: - Helpers

    private func formatNumber(_ number: Int) -> String {
        if number >= 1000 {
            let double = Double(number) / 1000.0
            return String(format: "%.1fk", double)
        }
        return "\(number)"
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
