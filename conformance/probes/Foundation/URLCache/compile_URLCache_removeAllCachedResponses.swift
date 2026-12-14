// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_compile_URLCache_removeAllCachedResponses(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLCache) -> () -> Void = URLCache.removeAllCachedResponses
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
