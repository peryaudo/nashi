// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_remove_memory_metadata_variations(_ r: Recorder) {
    let files = FileManager.default
    let root = files.temporaryDirectory.appendingPathComponent("nashi-urlcache-remove_memory_metadata_variations", isDirectory: true)
    try? files.removeItem(at: root)
    do {
        try files.createDirectory(at: root, withIntermediateDirectories: false)
    } catch {
        r.record("createdTemporaryDirectory", false)
        return
    }
    defer { try? files.removeItem(at: root) }

    let otherURL = URL(string: "https://example.invalid/other")!
    let other = URLRequest(url: otherURL)
    let otherMetadata = HTTPURLResponse(url: otherURL, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: nil)!
    let otherEntry = CachedURLResponse(response: otherMetadata, data: Data(repeating: 42, count: 200))

    func measure(
        _ label: String,
        count: Int,
        path: String = "/item",
        headers: [String: String]? = nil,
        userInfo: [AnyHashable: Any]? = nil
    ) {
        let directory = root.appendingPathComponent(label, isDirectory: true)
        let cache = URLCache(memoryCapacity: 65536, diskCapacity: 1048576, directory: directory)
        let url = URL(string: "https://example.invalid" + path)!
        let request = URLRequest(url: url)
        let metadata = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: headers)!
        let entry = CachedURLResponse(response: metadata, data: Data(repeating: 42, count: count),
                                      userInfo: userInfo, storagePolicy: .allowed)
        cache.storeCachedResponse(entry, for: request)
        cache.storeCachedResponse(otherEntry, for: other)
        r.record(label + "_hitsBefore", [cache.cachedResponse(for: request) != nil,
                                         cache.cachedResponse(for: other) != nil])
        r.record(label + "_memoryBefore", cache.currentMemoryUsage)
        cache.removeCachedResponse(for: request)
        r.record(label + "_memoryAfter", cache.currentMemoryUsage)
        r.record(label + "_hitsAfter", [cache.cachedResponse(for: request) != nil,
                                        cache.cachedResponse(for: other) != nil])
    }

    measure("baseline", count: 200)
    measure("longURL", count: 200, path: "/item/" + String(repeating: "a", count: 128))
    measure("headers", count: 200, headers: ["X-Probe": String(repeating: "a", count: 128)])
    measure("userInfo", count: 200, userInfo: ["probe": String(repeating: "a", count: 128)])
}
