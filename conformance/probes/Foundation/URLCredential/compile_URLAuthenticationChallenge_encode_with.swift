// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLAuthenticationChallenge_encode_with(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLAuthenticationChallenge) -> (NSCoder) -> Void = { $0.encode }
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
