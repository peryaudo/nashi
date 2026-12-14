// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_compile_CachedURLResponse_init_coder(_ r: Recorder) {
    func checkDeclaration() {
        let _: (NSCoder) -> CachedURLResponse? = CachedURLResponse.init(coder:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
