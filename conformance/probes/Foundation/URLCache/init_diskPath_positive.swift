// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_init_diskPath_positive(_ r: Recorder) {
    for input in [1024, 10485760] {
        let cache = URLCache(memoryCapacity: input, diskCapacity: input, diskPath: nil)
        r.record("memory\(input)", cache.memoryCapacity)
        r.record("disk\(input)", cache.diskCapacity)
    }
}
