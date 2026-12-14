// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_compile_CachedURLResponse_response(_ r: Recorder) {
    func checkDeclaration() {
        let _: KeyPath<CachedURLResponse, URLResponse> = \CachedURLResponse.response
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
