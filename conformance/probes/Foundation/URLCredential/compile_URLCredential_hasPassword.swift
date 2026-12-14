// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLCredential_hasPassword(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLCredential) -> Bool = { $0.hasPassword }
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
