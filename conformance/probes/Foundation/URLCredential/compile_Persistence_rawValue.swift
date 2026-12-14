// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_Persistence_rawValue(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLCredential.Persistence) -> UInt = { $0.rawValue }
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
