// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_directory_reopen_variant(_ r: Recorder) {
    let files = FileManager.default
    let root = files.temporaryDirectory.appendingPathComponent("nashi-urlcache-directory_reopen_variant", isDirectory: true)
    try? files.removeItem(at: root)
    do {
        try files.createDirectory(at: root, withIntermediateDirectories: false)
    } catch {
        r.record("createdTemporaryDirectory", false)
        return
    }
    defer { try? files.removeItem(at: root) }
    let directory = root.appendingPathComponent("cache", isDirectory: true)

    let request = URLRequest(url: URL(string: "https://example.invalid/item")!)
    let data = Data(repeating: 42, count: 1470)
    let metadata = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: nil)!
    let entry = CachedURLResponse(response: metadata, data: data, storagePolicy: .allowed)

    let second = URLCache(memoryCapacity: 0, diskCapacity: 1048576, directory: directory)
    do {
        let first = URLCache(memoryCapacity: 0, diskCapacity: 1048576, directory: directory)
        first.storeCachedResponse(entry, for: request)
        r.record("foundInFirst", first.cachedResponse(for: request) != nil)
        r.record("foundConcurrently", second.cachedResponse(for: request) != nil)
        withExtendedLifetime(first) {}
    }
    r.record("foundAfterRelease", second.cachedResponse(for: request) != nil)
    let reopened = URLCache(memoryCapacity: 0, diskCapacity: 1048576, directory: directory)
    r.record("foundAfterReopen", reopened.cachedResponse(for: request) != nil)
}
