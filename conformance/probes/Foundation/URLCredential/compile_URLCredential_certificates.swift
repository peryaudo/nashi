// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLCredential_certificates(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLCredential) -> [Any] = { $0.certificates }
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
