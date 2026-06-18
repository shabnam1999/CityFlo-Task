//
//  ImageCache.swift
//  GithubExplorerApp
//
//  Created by Shabnam on 18/06/26.
//

import UIKit

public actor ImageCache {
    public static let shared = ImageCache()
    private let cache = NSCache<NSURL, UIImage>()

    private init() {
        // Limit cache size to avoid memory issues
        cache.countLimit = 100
    }

    public func insert(_ image: UIImage, for url: URL) {
        cache.setObject(image, forKey: url as NSURL)
    }

    public func get(for url: URL) -> UIImage? {
        cache.object(forKey: url as NSURL)
    }

    public func clear() {
        cache.removeAllObjects()
    }
}
