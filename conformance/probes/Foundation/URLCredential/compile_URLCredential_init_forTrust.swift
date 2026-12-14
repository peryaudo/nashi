// SPDX-License-Identifier: Apache-2.0
import Foundation
import Security
import ProbeKit

func probe_Foundation_URLCredential_compile_URLCredential_init_forTrust(_ r: Recorder) {
    func checkDeclaration() {
        let _: (SecTrust) -> URLCredential = URLCredential.init(forTrust:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
