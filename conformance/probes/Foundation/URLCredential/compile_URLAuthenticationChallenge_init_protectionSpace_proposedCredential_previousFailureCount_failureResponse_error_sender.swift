// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLAuthenticationChallenge_init_protectionSpace_proposedCredential_previousFailureCount_failureResponse_error_sender(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLProtectionSpace, URLCredential?, Int, URLResponse?, (any Error)?, any URLAuthenticationChallengeSender) -> URLAuthenticationChallenge = URLAuthenticationChallenge.init(protectionSpace:proposedCredential:previousFailureCount:failureResponse:error:sender:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
