// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_constant_NSURLProtectionSpaceHTTP(_ r: Recorder) {
    func checkDeclaration() {
        let _: String = NSURLProtectionSpaceHTTP
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
