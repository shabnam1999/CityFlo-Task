//
//  Repository.swift
//  GithubExplorerApp
//
//  Created by Shabnam on 18/06/26.
//

import Foundation

public struct Repository: Codable, Sendable, Identifiable, Equatable {
    public let id: Int
    public let name: String
    public let fullName: String
    public let description: String?
    public let owner: Owner
    public let stargazersCount: Int
    public let forksCount: Int
    public let watchersCount: Int
    public let openIssuesCount: Int
    public let language: String?
    public let htmlUrl: String

    public init(
        id: Int,
        name: String,
        fullName: String,
        description: String?,
        owner: Owner,
        stargazersCount: Int,
        forksCount: Int,
        watchersCount: Int,
        openIssuesCount: Int,
        language: String?,
        htmlUrl: String
    ) {
        self.id = id
        self.name = name
        self.fullName = fullName
        self.description = description
        self.owner = owner
        self.stargazersCount = stargazersCount
        self.forksCount = forksCount
        self.watchersCount = watchersCount
        self.openIssuesCount = openIssuesCount
        self.language = language
        self.htmlUrl = htmlUrl
    }
}
