// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_compile_URLCache_storeCachedResponse_for(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLCache) -> (CachedURLResponse, URLRequest) -> Void = URLCache.storeCachedResponse(_:for:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
