// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_conforms_URLCredential_Sendable(_ r: Recorder) {
    func checkDeclaration() {
        func require<T: Sendable>(_ type: T.Type) {}
        require(URLCredential.self)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
