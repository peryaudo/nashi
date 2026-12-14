// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLAuthenticationChallenge_proposedCredential(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLAuthenticationChallenge) -> URLCredential? = { $0.proposedCredential }
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
