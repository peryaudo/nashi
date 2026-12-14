// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_stored_response_round_trip(_ r: Recorder) {
    let files = FileManager.default
    let root = files.temporaryDirectory.appendingPathComponent("nashi-urlcache-stored_response_round_trip", isDirectory: true)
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
    let request = URLRequest(url: URL(string: "https://example.invalid/item")!)

    let data = Data(repeating: 42, count: 3)
    let metadata = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: "HTTP/1.1",
                                   headerFields: ["Content-Type": "text/plain"])!
    let entry = CachedURLResponse(response: metadata, data: data,
                                  userInfo: ["label": "value", "count": 3], storagePolicy: .allowed)
    cache.storeCachedResponse(entry, for: request)
    let found = cache.cachedResponse(for: URLRequest(url: request.url!))
    r.record("found", found != nil)
    r.record("sameObject", found === entry)
    r.record("sameData", found?.data == data)
    r.record("sameURL", found?.response.url == metadata.url)
    r.record("sameMIMEType", found?.response.mimeType == metadata.mimeType)
    r.record("samePolicy", found?.storagePolicy == entry.storagePolicy)
    r.record("label", found?.userInfo?["label"] as? String as Any)
    r.record("count", found?.userInfo?["count"] as? Int as Any)
}
