// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_conforms_URLAuthenticationChallenge_Equatable(_ r: Recorder) {
    func checkDeclaration() {
        func require<T: Equatable>(_ type: T.Type) {}
        require(URLAuthenticationChallenge.self)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
