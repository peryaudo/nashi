// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_compile_URLCache_diskCapacity(_ r: Recorder) {
    func checkDeclaration() {
        let _: ReferenceWritableKeyPath<URLCache, Int> = \URLCache.diskCapacity
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
