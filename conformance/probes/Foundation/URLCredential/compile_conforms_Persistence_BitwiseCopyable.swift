// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_conforms_Persistence_BitwiseCopyable(_ r: Recorder) {
    func checkDeclaration() {
        func require<T: BitwiseCopyable>(_ type: T.Type) {}
        require(URLCredential.Persistence.self)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
