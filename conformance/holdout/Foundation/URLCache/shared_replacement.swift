// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_shared_replacement(_ r: Recorder) {
    let files = FileManager.default
    let root = files.temporaryDirectory.appendingPathComponent("nashi-urlcache-shared_replacement", isDirectory: true)
    try? files.removeItem(at: root)
    do {
        try files.createDirectory(at: root, withIntermediateDirectories: false)
    } catch {
        r.record("createdTemporaryDirectory", false)
        return
    }
    defer { try? files.removeItem(at: root) }
    let directory = root.appendingPathComponent("cache", isDirectory: true)
    let cache = URLCache(memoryCapacity: 16384, diskCapacity: 32768, directory: directory)

    let original = URLCache.shared
    defer { URLCache.shared = original }
    r.record("sameOnSecondRead", original === URLCache.shared)
    r.record("initialMemoryCapacity", original.memoryCapacity)
    r.record("initialDiskCapacity", original.diskCapacity)
    URLCache.shared = cache
    r.record("assignedIdentity", URLCache.shared === cache)
}
