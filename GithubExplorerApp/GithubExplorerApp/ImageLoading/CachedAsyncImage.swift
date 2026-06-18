//
//  CachedAsyncImage.swift
//  GithubExplorerApp
//
//  Created by Shabnam on 18/06/26.
//

import SwiftUI

public struct CachedAsyncImage<Content: View, Placeholder: View>: View {
    private let url: URL?
    private let content: (Image) -> Content
    private let placeholder: () -> Placeholder

    @State private var phase: ImageLoadingPhase = .loading

    private enum ImageLoadingPhase: Sendable {
        case loading
        case success(UIImage)
        case failure
    }

    public init(
        url: URL?,
        @ViewBuilder content: @escaping (Image) -> Content,
        @ViewBuilder placeholder: @escaping () -> Placeholder
    ) {
        self.url = url
        self.content = content
        self.placeholder = placeholder
    }

    public var body: some View {
        Group {
            switch phase {
            case .loading:
                placeholder()
            case .success(let uiImage):
                content(Image(uiImage: uiImage))
            case .failure:
                // Fallback to placeholder on failure
                placeholder()
            }
        }
        .task(id: url) {
            await loadImage()
        }
    }

    private func loadImage() async {
        guard let url = url else {
            phase = .failure
            return
        }

        // Check memory cache first
        if let cachedImage = await ImageCache.shared.get(for: url) {
            phase = .success(cachedImage)
            return
        }

        // Fetch from network
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            guard let uiImage = UIImage(data: data) else {
                phase = .failure
                return
            }

            // Save to memory cache
            await ImageCache.shared.insert(uiImage, for: url)

            // Verify cancellation before state update
            if !Task.isCancelled {
                phase = .success(uiImage)
            }
        } catch {
            if !Task.isCancelled {
                phase = .failure
            }
        }
    }
}
