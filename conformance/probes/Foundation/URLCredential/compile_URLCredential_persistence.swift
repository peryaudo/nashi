// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLCredential_persistence(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLCredential) -> URLCredential.Persistence = { $0.persistence }
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
