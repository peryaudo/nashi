// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_authchallengedisposition_raw_values(_ r: Recorder) {
    typealias Value = URLSession.AuthChallengeDisposition
    r.record("cancelAuthenticationChallenge", Value.cancelAuthenticationChallenge.rawValue)
    r.record("performDefaultHandling", Value.performDefaultHandling.rawValue)
    r.record("rejectProtectionSpace", Value.rejectProtectionSpace.rawValue)
    r.record("useCredential", Value.useCredential.rawValue)
}
