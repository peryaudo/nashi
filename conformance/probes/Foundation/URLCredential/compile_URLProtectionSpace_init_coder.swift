// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLProtectionSpace_init_coder(_ r: Recorder) {
    func checkDeclaration() {
        let _: (NSCoder) -> URLProtectionSpace? = URLProtectionSpace.init(coder:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
