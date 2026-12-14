// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_AuthChallengeDisposition_rejectProtectionSpace(_ r: Recorder) {
    func check() { let _: URLSession.AuthChallengeDisposition = .rejectProtectionSpace }
    _ = check
    r.record("compiled", true)
}
