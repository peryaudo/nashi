// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLCredential_init_user_password_persistence(_ r: Recorder) {
    func checkDeclaration() {
        let _: (String, String, URLCredential.Persistence) -> URLCredential = URLCredential.init(user:password:persistence:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
