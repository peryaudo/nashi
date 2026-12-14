// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_compile_URLCache_currentDiskUsage(_ r: Recorder) {
    func checkDeclaration() {
        let _: KeyPath<URLCache, Int> = \URLCache.currentDiskUsage
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
