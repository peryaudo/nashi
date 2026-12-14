// SPDX-License-Identifier: Apache-2.0
import Foundation
import Security
import ProbeKit

func probe_Foundation_URLCredential_compile_URLCredential_identity(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLCredential) -> SecIdentity? = { $0.identity }
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
