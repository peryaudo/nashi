// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLAuthenticationChallengeSender_rejectProtectionSpaceAndContinue_with(_ r: Recorder) {
    func checkDeclaration() {
        let _: (any URLAuthenticationChallengeSender, URLAuthenticationChallenge) -> Void = { sender, challenge in
            #if canImport(ObjectiveC)
            sender.rejectProtectionSpaceAndContinue?(with: challenge)
            #else
            sender.rejectProtectionSpaceAndContinue(with: challenge)
            #endif
        }
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
