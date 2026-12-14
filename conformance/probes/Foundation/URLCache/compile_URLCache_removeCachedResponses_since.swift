// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_compile_URLCache_removeCachedResponses_since(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLCache) -> (Date) -> Void = URLCache.removeCachedResponses(since:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
