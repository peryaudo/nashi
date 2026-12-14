// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_type_URLCredential_Persistence(_ r: Recorder) {
    func checkDeclaration() {
        let _: Any.Type = URLCredential.Persistence.self
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
