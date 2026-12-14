// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_set_memory_capacity_positive(_ r: Recorder) {
    let files = FileManager.default
    let root = files.temporaryDirectory.appendingPathComponent("nashi-urlcache-set_memory_capacity_positive", isDirectory: true)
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

    for value in [1024, 10485760] {
        cache.memoryCapacity = value
        r.record("capacity\(value)", cache.memoryCapacity)
    }
}
