// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLProtectionSpace_port(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLProtectionSpace) -> Int = { $0.port }
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
