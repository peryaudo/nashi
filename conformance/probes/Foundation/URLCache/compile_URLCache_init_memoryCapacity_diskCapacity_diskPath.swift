// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_compile_URLCache_init_memoryCapacity_diskCapacity_diskPath(_ r: Recorder) {
    func checkDeclaration() {
        let _: (Int, Int, String?) -> URLCache = URLCache.init(memoryCapacity:diskCapacity:diskPath:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
