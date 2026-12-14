// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_init_diskPath_zero(_ r: Recorder) {
    for input in [0] {
        let cache = URLCache(memoryCapacity: input, diskCapacity: input, diskPath: nil)
        r.record("memory\(input)", cache.memoryCapacity)
        r.record("disk\(input)", cache.diskCapacity)
    }
}
