// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_type_URLSession_AuthChallengeDisposition(_ r: Recorder) {
    let _: URLSession.AuthChallengeDisposition.Type = URLSession.AuthChallengeDisposition.self
    r.record("compiled", true)
}
