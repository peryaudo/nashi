// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_compile_URLCache_init_memoryCapacity_diskCapacity_directory(_ r: Recorder) {
    func checkDeclaration() {
        let _: (Int, Int, URL?) -> URLCache = URLCache.init(memoryCapacity:diskCapacity:directory:)
        let _: URLCache = URLCache(memoryCapacity: 1, diskCapacity: 0)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
