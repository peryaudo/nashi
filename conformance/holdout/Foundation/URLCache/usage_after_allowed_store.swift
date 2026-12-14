// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_usage_after_allowed_store(_ r: Recorder) {
    let files = FileManager.default
    let root = files.temporaryDirectory.appendingPathComponent("nashi-urlcache-usage_after_allowed_store", isDirectory: true)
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
    let data = Data(repeating: 42, count: 513)
    let metadata = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: nil)!
    let entry = CachedURLResponse(response: metadata, data: data, storagePolicy: .allowed)

    r.record("freshMemory", cache.currentMemoryUsage)
    r.record("freshDisk", cache.currentDiskUsage)
    cache.storeCachedResponse(entry, for: request)
    r.record("memory", cache.currentMemoryUsage)
    r.record("diskImmediate", cache.currentDiskUsage)
    _ = RunLoop.current.run(mode: .default, before: Date(timeIntervalSinceNow: 0.05))
    r.record("diskAfterTurn", cache.currentDiskUsage)
}
