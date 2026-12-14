// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_store_custom_scheme(_ r: Recorder) {
    let files = FileManager.default
    let root = files.temporaryDirectory.appendingPathComponent("nashi-urlcache-store_custom_scheme", isDirectory: true)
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
    let request = URLRequest(url: URL(string: "sample://example.invalid/item")!)

    let data = Data([1, 2, 3])
    let metadata = URLResponse(url: request.url!, mimeType: "text/plain", expectedContentLength: data.count, textEncodingName: nil)
    let entry = CachedURLResponse(response: metadata, data: data)

    cache.storeCachedResponse(entry, for: request)
    r.record("found", cache.cachedResponse(for: request) != nil)
}
