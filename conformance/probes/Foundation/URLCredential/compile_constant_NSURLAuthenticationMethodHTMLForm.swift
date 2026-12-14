// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_constant_NSURLAuthenticationMethodHTMLForm(_ r: Recorder) {
    func checkDeclaration() {
        let _: String = NSURLAuthenticationMethodHTMLForm
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
