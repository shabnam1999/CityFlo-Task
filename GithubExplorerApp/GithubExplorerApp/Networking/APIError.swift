//
//  APIError.swift
//  GithubExplorerApp
//
//  Created by Shabnam on 18/06/26.
//

import Foundation

public enum APIError: Error, LocalizedError, Sendable {
    case invalidURL
    case requestFailed(statusCode: Int)
    case decodingFailed(Error)
    case rateLimitExceeded
    case noData
    case unknown(Error)

    public var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The URL constructed for the request is invalid."
        case .requestFailed(let statusCode):
            if statusCode == 403 {
                return "API rate limit exceeded. Please try again later."
            }
            return "Network request failed with status code: \(statusCode)."
        case .decodingFailed(let error):
            return "Failed to parse the server response: \(error.localizedDescription)"
        case .rateLimitExceeded:
            return "GitHub API rate limit exceeded. Please wait a bit before requesting again."
        case .noData:
            return "The server returned no data."
        case .unknown(let error):
            return error.localizedDescription
        }
    }
}
