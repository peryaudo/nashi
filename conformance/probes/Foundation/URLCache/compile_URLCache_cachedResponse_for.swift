// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_compile_URLCache_cachedResponse_for(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLCache) -> (URLRequest) -> CachedURLResponse? = URLCache.cachedResponse(for:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
