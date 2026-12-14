// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_remove_since_header(_ r: Recorder) {
    let files = FileManager.default
    let root = files.temporaryDirectory.appendingPathComponent("nashi-urlcache-remove_since_header", isDirectory: true)
    try? files.removeItem(at: root)
    do {
        try files.createDirectory(at: root, withIntermediateDirectories: false)
    } catch {
        r.record("createdTemporaryDirectory", false)
        return
    }
    defer { try? files.removeItem(at: root) }
    let directory = root.appendingPathComponent("cache", isDirectory: true)
    let cache = URLCache(memoryCapacity: 65536, diskCapacity: 1048576, directory: directory)
    let request = URLRequest(url: URL(string: "https://example.invalid/item")!)
    let data = Data(repeating: 42, count: 200)
    let metadata = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: ["Date": "Sat, 01 Jan 2000 00:00:00 GMT"])!
    let entry = CachedURLResponse(response: metadata, data: data, storagePolicy: .allowed)
    let cutoff = Date(timeIntervalSince1970: 1262304000)

    let other = URLRequest(url: URL(string: "https://example.invalid/other")!)
    let otherMetadata = HTTPURLResponse(url: other.url!, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: nil)!
    let otherEntry = CachedURLResponse(response: otherMetadata, data: data)
    cache.storeCachedResponse(entry, for: request)
    cache.storeCachedResponse(otherEntry, for: other)
    r.record("before", [cache.cachedResponse(for: request) != nil, cache.cachedResponse(for: other) != nil])
    r.record("memoryBefore", cache.currentMemoryUsage)
    r.record("diskBefore", cache.currentDiskUsage)
    cache.removeCachedResponses(since: cutoff)
    r.record("after", [cache.cachedResponse(for: request) != nil, cache.cachedResponse(for: other) != nil])
    r.record("memoryAfter", cache.currentMemoryUsage)
    r.record("diskAfter", cache.currentDiskUsage)
}
