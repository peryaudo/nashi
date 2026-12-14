// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_lookup_key_alternate_query(_ r: Recorder) {
    let files = FileManager.default
    let root = files.temporaryDirectory.appendingPathComponent("nashi-urlcache-lookup_key_alternate_query", isDirectory: true)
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
    let request = URLRequest(url: URL(string: "https://example.invalid/item?q=one#first")!)
    let data = Data(repeating: 42, count: 17)
    let metadata = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: nil)!
    let entry = CachedURLResponse(response: metadata, data: data, storagePolicy: .allowed)

    cache.storeCachedResponse(entry, for: request)
    var lookup = request
    lookup.url = URL(string: "https://example.invalid/item?q=three#first")!
    r.record("originalHit", cache.cachedResponse(for: request) != nil)
    r.record("changedHit", cache.cachedResponse(for: lookup) != nil)
}
