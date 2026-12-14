// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_AuthChallengeDisposition_useCredential(_ r: Recorder) {
    func check() { let _: URLSession.AuthChallengeDisposition = .useCredential }
    _ = check
    r.record("compiled", true)
}
