// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLAuthenticationChallengeSender_continueWithoutCredential_for(_ r: Recorder) {
    func checkDeclaration() {
        let _: (any URLAuthenticationChallengeSender) -> (URLAuthenticationChallenge) -> Void = { $0.continueWithoutCredential }
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
