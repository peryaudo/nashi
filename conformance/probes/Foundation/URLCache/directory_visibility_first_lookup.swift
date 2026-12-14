// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_directory_visibility_first_lookup(_ r: Recorder) {
    let files = FileManager.default
    let root = files.temporaryDirectory.appendingPathComponent(
        "nashi-urlcache-directory-visibility-first-lookup", isDirectory: true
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
    let url = URL(string: "https://example.invalid/visibility")!
    let request = URLRequest(url: url)
    let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: nil)!
    let entry = CachedURLResponse(response: response, data: Data(repeating: 23, count: 800))
    let writer = URLCache(memoryCapacity: 8_192, diskCapacity: 10_485_760, directory: directory)
    let second = URLCache(memoryCapacity: 8_192, diskCapacity: 10_485_760, directory: directory)

    func recordDiskState(_ stage: String) {
        r.record(stage + "DirectoryExists", files.fileExists(atPath: directory.path))
        r.record(stage + "WriterDiskUsage", writer.currentDiskUsage)
        r.record(stage + "SecondDiskUsage", second.currentDiskUsage)
    }

    writer.storeCachedResponse(entry, for: request)
    recordDiskState("afterStore")
    r.record("secondHitBeforeWriterLookup", second.cachedResponse(for: request) != nil)
    recordDiskState("afterSecondLookup")
    r.record("writerHit", writer.cachedResponse(for: request) != nil)
    recordDiskState("afterWriterLookup")
}
