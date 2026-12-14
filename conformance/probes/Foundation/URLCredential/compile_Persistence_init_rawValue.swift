// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_Persistence_init_rawValue(_ r: Recorder) {
    func checkDeclaration() {
        let _: (UInt) -> URLCredential.Persistence? = URLCredential.Persistence.init(rawValue:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
