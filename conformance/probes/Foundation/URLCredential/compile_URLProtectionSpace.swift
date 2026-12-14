// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLProtectionSpace(_ r: Recorder) {
    func checkDeclaration() {
        let _: Any.Type = URLProtectionSpace.self
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
