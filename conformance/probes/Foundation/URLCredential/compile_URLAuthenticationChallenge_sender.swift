// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLAuthenticationChallenge_sender(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLAuthenticationChallenge) -> (any URLAuthenticationChallengeSender)? = { $0.sender }
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
