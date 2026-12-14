// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_init_default_directory_usable(_ r: Recorder) {
    let cache = URLCache(memoryCapacity: 65536, diskCapacity: 0, directory: nil)
    let request = URLRequest(url: URL(string: "https://example.invalid/default-directory")!)
    let data = Data(repeating: 42, count: 3)
    let metadata = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: nil)!
    let entry = CachedURLResponse(response: metadata, data: data, storagePolicy: .allowedInMemoryOnly)

    defer { cache.removeCachedResponse(for: request) }
    cache.storeCachedResponse(entry, for: request)
    r.record("found", cache.cachedResponse(for: request) != nil)
}
