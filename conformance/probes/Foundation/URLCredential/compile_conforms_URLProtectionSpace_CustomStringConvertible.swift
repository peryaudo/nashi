// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_conforms_URLProtectionSpace_CustomStringConvertible(_ r: Recorder) {
    func checkDeclaration() {
        func require<T: CustomStringConvertible>(_ type: T.Type) {}
        require(URLProtectionSpace.self)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
