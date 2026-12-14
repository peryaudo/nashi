// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_conf_URLSession_AuthChallengeDisposition_BitwiseCopyable(_ r: Recorder) {
    func check<T: BitwiseCopyable>(_: T.Type) {}
    check(URLSession.AuthChallengeDisposition.self)
    r.record("compiled", true)
}
