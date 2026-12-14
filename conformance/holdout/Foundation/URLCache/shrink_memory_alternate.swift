// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_shrink_memory_alternate(_ r: Recorder) {
    let files = FileManager.default
    let root = files.temporaryDirectory.appendingPathComponent("nashi-urlcache-shrink_memory_alternate", isDirectory: true)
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

    let requests = ["first", "second", "third"].map {
        URLRequest(url: URL(string: "https://example.invalid/" + $0)!)
    }
    for request in requests {
        let data = Data(repeating: 42, count: 1400)
        let metadata = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: nil)!
        cache.storeCachedResponse(CachedURLResponse(response: metadata, data: data, storagePolicy: .allowedInMemoryOnly), for: request)
    }
    r.record("before", requests.reversed().map { cache.cachedResponse(for: $0) != nil })
    r.record("usageBefore", cache.currentMemoryUsage)
    cache.memoryCapacity = cache.currentMemoryUsage * 2 / 3
    r.record("after", requests.map { cache.cachedResponse(for: $0) != nil })
    r.record("usageAfter", cache.currentMemoryUsage)
}
