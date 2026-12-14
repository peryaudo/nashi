// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLProtectionSpace_proxyType(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLProtectionSpace) -> String? = { $0.proxyType }
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
