// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLAuthenticationChallengeSender_cancel(_ r: Recorder) {
    func checkDeclaration() {
        let _: (any URLAuthenticationChallengeSender) -> (URLAuthenticationChallenge) -> Void = { $0.cancel }
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
