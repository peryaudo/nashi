// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLProtectionSpace_receivesCredentialSecurely(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLProtectionSpace) -> Bool = { $0.receivesCredentialSecurely }
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
