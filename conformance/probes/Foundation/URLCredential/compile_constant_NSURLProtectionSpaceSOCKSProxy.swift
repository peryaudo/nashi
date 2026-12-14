// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_constant_NSURLProtectionSpaceSOCKSProxy(_ r: Recorder) {
    func checkDeclaration() {
        let _: String = NSURLProtectionSpaceSOCKSProxy
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
