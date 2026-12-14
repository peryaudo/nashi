// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_directory_visibility_after_run_loop(_ r: Recorder) {
    let files = FileManager.default
    let root = files.temporaryDirectory.appendingPathComponent(
        "nashi-urlcache-directory-visibility-after-run-loop", isDirectory: true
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
    let reader = URLCache(memoryCapacity: 8_192, diskCapacity: 10_485_760, directory: directory)

    writer.storeCachedResponse(entry, for: request)
    let loop = RunLoop.current
    let timer = Timer(timeInterval: 0.1, repeats: false) { _ in }
    loop.add(timer, forMode: .default)
    loop.run(until: Date(timeIntervalSinceNow: 0.1))
    timer.invalidate()

    withExtendedLifetime(writer) {
        r.record("readerHit", reader.cachedResponse(for: request)?.data == entry.data)
    }
}
