// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLAuthenticationChallenge_failureResponse(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLAuthenticationChallenge) -> URLResponse? = { $0.failureResponse }
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
