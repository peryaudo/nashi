// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLAuthenticationChallenge_init_authenticationChallenge_sender(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLAuthenticationChallenge, any URLAuthenticationChallengeSender) -> URLAuthenticationChallenge = URLAuthenticationChallenge.init(authenticationChallenge:sender:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
