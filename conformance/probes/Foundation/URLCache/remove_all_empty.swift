// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_remove_all_empty(_ r: Recorder) {
    let cache = URLCache(memoryCapacity: 65536, diskCapacity: 0, directory: nil)
    let request = URLRequest(url: URL(string: "https://example.invalid/remove-all-empty")!)
    cache.removeAllCachedResponses()
    r.record("found", cache.cachedResponse(for: request) != nil)
    r.record("memory", cache.currentMemoryUsage)
    r.record("disk", cache.currentDiskUsage)
}
