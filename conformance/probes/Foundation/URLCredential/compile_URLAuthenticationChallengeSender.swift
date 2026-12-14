// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLAuthenticationChallengeSender(_ r: Recorder) {
    func checkDeclaration() {
        let _: Any.Type = (any URLAuthenticationChallengeSender).self
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
