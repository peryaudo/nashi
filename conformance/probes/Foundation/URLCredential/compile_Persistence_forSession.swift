// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_Persistence_forSession(_ r: Recorder) {
    func checkDeclaration() {
        let _: URLCredential.Persistence = .forSession
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
