//
//  SearchResult.swift
//  GithubExplorerApp
//
//  Created by Shabnam on 18/06/26.
//

import Foundation

public struct SearchResult<T: Codable & Sendable>: Codable, Sendable {
    public let totalCount: Int
    public let items: [T]

    public init(totalCount: Int, items: [T]) {
        self.totalCount = totalCount
        self.items = items
    }
}
