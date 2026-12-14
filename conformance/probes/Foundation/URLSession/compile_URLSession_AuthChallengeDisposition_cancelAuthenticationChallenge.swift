// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_AuthChallengeDisposition_cancelAuthenticationChallenge(_ r: Recorder) {
    func check() { let _: URLSession.AuthChallengeDisposition = .cancelAuthenticationChallenge }
    _ = check
    r.record("compiled", true)
}
