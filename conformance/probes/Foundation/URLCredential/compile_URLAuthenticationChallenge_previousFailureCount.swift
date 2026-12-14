// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLAuthenticationChallenge_previousFailureCount(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLAuthenticationChallenge) -> Int = { $0.previousFailureCount }
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
