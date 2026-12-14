// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_Persistence_none(_ r: Recorder) {
    func checkDeclaration() {
        let _: URLCredential.Persistence = .none
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
