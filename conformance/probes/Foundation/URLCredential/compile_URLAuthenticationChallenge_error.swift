// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLAuthenticationChallenge_error(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLAuthenticationChallenge) -> (any Error)? = { $0.error }
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
