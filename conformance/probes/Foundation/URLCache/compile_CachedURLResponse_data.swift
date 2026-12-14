// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_compile_CachedURLResponse_data(_ r: Recorder) {
    func checkDeclaration() {
        let _: KeyPath<CachedURLResponse, Data> = \CachedURLResponse.data
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
