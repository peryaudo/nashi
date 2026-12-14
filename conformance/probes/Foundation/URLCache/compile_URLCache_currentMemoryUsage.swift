// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_compile_URLCache_currentMemoryUsage(_ r: Recorder) {
    func checkDeclaration() {
        let _: KeyPath<URLCache, Int> = \URLCache.currentMemoryUsage
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
