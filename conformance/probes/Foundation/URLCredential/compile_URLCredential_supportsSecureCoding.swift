// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLCredential_supportsSecureCoding(_ r: Recorder) {
    func checkDeclaration() {
        let _: Bool = URLCredential.supportsSecureCoding
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
