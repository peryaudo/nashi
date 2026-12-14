// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLProtectionSpace_supportsSecureCoding(_ r: Recorder) {
    func checkDeclaration() {
        let _: Bool = URLProtectionSpace.supportsSecureCoding
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
