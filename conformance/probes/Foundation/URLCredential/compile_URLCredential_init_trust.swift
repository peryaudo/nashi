// SPDX-License-Identifier: Apache-2.0
import Foundation
import Security
import ProbeKit

func probe_Foundation_URLCredential_compile_URLCredential_init_trust(_ r: Recorder) {
    func checkDeclaration() {
        let _: (SecTrust) -> URLCredential = URLCredential.init(trust:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
