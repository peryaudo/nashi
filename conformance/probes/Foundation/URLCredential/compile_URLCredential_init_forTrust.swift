// SPDX-License-Identifier: Apache-2.0
import Foundation
import Security
import ProbeKit

func probe_Foundation_URLCredential_compile_URLCredential_init_forTrust(_ r: Recorder) {
    func checkDeclaration(_ trust: SecTrust) {
        let _: URLCredential = URLCredential(trust: trust)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
