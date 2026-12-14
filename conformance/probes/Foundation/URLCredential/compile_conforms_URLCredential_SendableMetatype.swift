// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_conforms_URLCredential_SendableMetatype(_ r: Recorder) {
    func checkDeclaration() {
        func require<T: SendableMetatype>(_ type: T.Type) {}
        require(URLCredential.self)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
