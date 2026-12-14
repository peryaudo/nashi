// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_AuthChallengeDisposition_init_rawValue(_ r: Recorder) {
    func check(_ rawValue: Int) {
        let _: URLSession.AuthChallengeDisposition? = URLSession.AuthChallengeDisposition(rawValue: rawValue)
    }
    _ = check
    r.record("compiled", true)
}
