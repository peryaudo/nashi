// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_constant_NSURLAuthenticationMethodDefault(_ r: Recorder) {
    func checkDeclaration() {
        let _: String = NSURLAuthenticationMethodDefault
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
