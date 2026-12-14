// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLCredential_password(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLCredential) -> String? = { $0.password }
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
