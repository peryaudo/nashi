// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_directory_reopen_after_hit(_ r: Recorder) {
    let files = FileManager.default
    let root = files.temporaryDirectory.appendingPathComponent(
        "nashi-urlcache-directory-reopen-after-hit", isDirectory: true
    )
    try? files.removeItem(at: root)
    do {
        try files.createDirectory(at: root, withIntermediateDirectories: false)
    } catch {
        r.record("createdTemporaryDirectory", false)
        return
    }
    defer { try? files.removeItem(at: root) }
    let directory = root.appendingPathComponent("cache", isDirectory: true)
    let url = URL(string: "https://example.invalid/reopen")!
    let request = URLRequest(url: url)
    let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: nil)!
    let entry = CachedURLResponse(response: response, data: Data(repeating: 23, count: 800))
    let second = URLCache(memoryCapacity: 8_192, diskCapacity: 10_485_760, directory: directory)

    do {
        let writer = URLCache(memoryCapacity: 8_192, diskCapacity: 10_485_760, directory: directory)
        writer.storeCachedResponse(entry, for: request)
        r.record("writerHit", writer.cachedResponse(for: request) != nil)
        r.record("secondHitWhileWriterLives", second.cachedResponse(for: request) != nil)
        withExtendedLifetime(writer) {}
    }

    let reopened = URLCache(memoryCapacity: 8_192, diskCapacity: 10_485_760, directory: directory)
    r.record("reopenedHit", reopened.cachedResponse(for: request) != nil)
}
