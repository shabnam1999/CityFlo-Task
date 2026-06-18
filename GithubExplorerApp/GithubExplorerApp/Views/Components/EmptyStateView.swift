//
//  EmptyStateView.swift
//  GithubExplorerApp
//
//  Created by Shabnam on 18/06/26.
//

import SwiftUI

public struct EmptyStateView: View {
    public let systemImageName: String
    public let title: String
    public let subtitle: String

    public init(systemImageName: String, title: String, subtitle: String) {
        self.systemImageName = systemImageName
        self.title = title
        self.subtitle = subtitle
    }

    public var body: some View {
        VStack(spacing: 12) {
            Image(systemName: systemImageName)
                .font(.system(size: 64))
                .foregroundColor(.secondary.opacity(0.6))
                
            Text(title)
                .font(.headline)
                .foregroundColor(.primary)
                
            Text(subtitle)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
