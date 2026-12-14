// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_store_post(_ r: Recorder) {
    let files = FileManager.default
    let root = files.temporaryDirectory.appendingPathComponent("nashi-urlcache-store_post", isDirectory: true)
    try? files.removeItem(at: root)
    do {
        try files.createDirectory(at: root, withIntermediateDirectories: false)
    } catch {
        r.record("createdTemporaryDirectory", false)
        return
    }
    defer { try? files.removeItem(at: root) }
    let directory = root.appendingPathComponent("cache", isDirectory: true)
    let cache = URLCache(memoryCapacity: 65536, diskCapacity: 0, directory: directory)
    let request = URLRequest(url: URL(string: "https://example.invalid/item")!)
    var post = request
    post.httpMethod = "POST"
    let data = Data(repeating: 42, count: 3)
    let metadata = HTTPURLResponse(url: post.url!, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: nil)!
    let entry = CachedURLResponse(response: metadata, data: data, storagePolicy: .allowed)

    cache.storeCachedResponse(entry, for: post)
    r.record("found", cache.cachedResponse(for: post) != nil)
}
