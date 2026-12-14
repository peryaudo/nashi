// SPDX-License-Identifier: Apache-2.0
import Foundation
import Security
import ProbeKit

func probe_Foundation_URLCredential_compile_URLCredential_init_identity_certificates_persistence(_ r: Recorder) {
    func checkDeclaration() {
        let _: (SecIdentity, [Any]?, URLCredential.Persistence) -> URLCredential = URLCredential.init(identity:certificates:persistence:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
