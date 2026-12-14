// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLAuthenticationChallengeSender_use_for(_ r: Recorder) {
    func checkDeclaration() {
        let _: (any URLAuthenticationChallengeSender) -> (URLCredential, URLAuthenticationChallenge) -> Void = { $0.use }
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
