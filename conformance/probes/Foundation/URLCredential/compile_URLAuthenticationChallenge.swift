// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLAuthenticationChallenge(_ r: Recorder) {
    func checkDeclaration() {
        let _: Any.Type = URLAuthenticationChallenge.self
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
