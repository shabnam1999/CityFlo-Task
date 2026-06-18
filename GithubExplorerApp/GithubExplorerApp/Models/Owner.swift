//
//  Owner.swift
//  GithubExplorerApp
//
//  Created by Shabnam on 18/06/26.
//

import Foundation

public struct Owner: Codable, Sendable, Identifiable, Equatable {
    public let id: Int
    public let login: String
    public let avatarUrl: String
    public let htmlUrl: String

    public init(id: Int, login: String, avatarUrl: String, htmlUrl: String) {
        self.id = id
        self.login = login
        self.avatarUrl = avatarUrl
        self.htmlUrl = htmlUrl
    }
}
