// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLAuthenticationChallenge_protectionSpace(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLAuthenticationChallenge) -> URLProtectionSpace = { $0.protectionSpace }
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
