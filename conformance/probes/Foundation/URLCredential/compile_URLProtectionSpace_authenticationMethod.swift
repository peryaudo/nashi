// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLProtectionSpace_authenticationMethod(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLProtectionSpace) -> String = { $0.authenticationMethod }
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
