// SPDX-License-Identifier: Apache-2.0
import Foundation
import Security
import ProbeKit

func probe_Foundation_URLCredential_compile_URLProtectionSpace_serverTrust(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLProtectionSpace) -> SecTrust? = { $0.serverTrust }
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
