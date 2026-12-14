// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_init_directory_positive(_ r: Recorder) {
    let files = FileManager.default
    let root = files.temporaryDirectory.appendingPathComponent("nashi-urlcache-init_directory_positive", isDirectory: true)
    try? files.removeItem(at: root)
    do {
        try files.createDirectory(at: root, withIntermediateDirectories: false)
    } catch {
        r.record("createdTemporaryDirectory", false)
        return
    }
    defer { try? files.removeItem(at: root) }
    let directory = root.appendingPathComponent("cache", isDirectory: true)

    for input in [1024, 10485760] {
        let cache = URLCache(memoryCapacity: input, diskCapacity: input, directory: directory)
        r.record("memory\(input)", cache.memoryCapacity)
        r.record("disk\(input)", cache.diskCapacity)
    }
}
