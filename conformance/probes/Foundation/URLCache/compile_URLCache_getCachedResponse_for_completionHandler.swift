// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_compile_URLCache_getCachedResponse_for_completionHandler(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLCache) -> (URLSessionDataTask, @escaping @Sendable (CachedURLResponse?) -> Void) -> Void = URLCache.getCachedResponse(for:completionHandler:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
