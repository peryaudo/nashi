// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_init_relative_disk_path(_ r: Recorder) {
    let files = FileManager.default
    let caches = files.urls(for: .cachesDirectory, in: .userDomainMask)[0]
    let name = "nashi-urlcache-relative-disk-path"
    let directory = caches.appendingPathComponent(name, isDirectory: true)
    defer { try? files.removeItem(at: directory) }

    let cache = URLCache(memoryCapacity: 65536, diskCapacity: 1048576, diskPath: name)
    r.record("afterInit", files.fileExists(atPath: directory.path))
    let request = URLRequest(url: URL(string: "https://example.invalid/item")!)
    let data = Data(repeating: 42, count: 1000)
    let metadata = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: nil)!
    let entry = CachedURLResponse(response: metadata, data: data, storagePolicy: .allowed)

    cache.storeCachedResponse(entry, for: request)
    r.record("afterStore", files.fileExists(atPath: directory.path))
}
