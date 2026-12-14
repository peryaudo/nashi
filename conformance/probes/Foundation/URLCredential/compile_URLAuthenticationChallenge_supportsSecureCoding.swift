// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLAuthenticationChallenge_supportsSecureCoding(_ r: Recorder) {
    func checkDeclaration() {
        let _: Bool = URLAuthenticationChallenge.supportsSecureCoding
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
