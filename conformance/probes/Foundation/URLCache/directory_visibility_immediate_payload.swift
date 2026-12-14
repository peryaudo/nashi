// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_directory_visibility_immediate_payload(_ r: Recorder) {
    let files = FileManager.default
    let root = files.temporaryDirectory.appendingPathComponent(
        "nashi-urlcache-directory-visibility-immediate-payload", isDirectory: true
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
    let payload = Data(repeating: 23, count: 800)
    let entry = CachedURLResponse(response: response, data: payload)
    let writer = URLCache(memoryCapacity: 8_192, diskCapacity: 10_485_760, directory: directory)
    let reader = URLCache(memoryCapacity: 8_192, diskCapacity: 10_485_760, directory: directory)

    writer.storeCachedResponse(entry, for: request)
    withExtendedLifetime(writer) {
        let cached = reader.cachedResponse(for: request)
        r.record("readerReturnedResponse", cached != nil)
        r.record("readerReturnedExactPayload", cached?.data == payload)
    }
}
