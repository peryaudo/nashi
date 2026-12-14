// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_AuthChallengeDisposition_rawValue(_ r: Recorder) {
    func check(_ value: URLSession.AuthChallengeDisposition) { let _: Int = value.rawValue }
    _ = check
    r.record("compiled", true)
}
