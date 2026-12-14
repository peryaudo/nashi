// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_compile_URLProtocol_cachedResponse(_ r: Recorder) {
    func checkDeclaration() {
        func read(_ instance: URLProtocol) -> CachedURLResponse? { instance.cachedResponse }
        _ = read
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
