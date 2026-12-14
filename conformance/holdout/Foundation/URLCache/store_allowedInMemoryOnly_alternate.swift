// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_store_allowedInMemoryOnly_alternate(_ r: Recorder) {
    let files = FileManager.default
    let root = files.temporaryDirectory.appendingPathComponent("nashi-urlcache-store_allowedInMemoryOnly_alternate", isDirectory: true)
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
    let data = Data(repeating: 42, count: 317)
    let metadata = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: nil)!
    let entry = CachedURLResponse(response: metadata, data: data, storagePolicy: .allowedInMemoryOnly)

    let memory = cache.currentMemoryUsage
    let disk = cache.currentDiskUsage
    cache.storeCachedResponse(entry, for: request)
    r.record("found", cache.cachedResponse(for: request) != nil)
    r.record("memoryChange", cache.currentMemoryUsage - memory)
    r.record("diskChange", cache.currentDiskUsage - disk)

    let second = URLCache(memoryCapacity: 65536, diskCapacity: 1048576, directory: directory)
    r.record("foundInSecondCache", second.cachedResponse(for: request) != nil)
}
