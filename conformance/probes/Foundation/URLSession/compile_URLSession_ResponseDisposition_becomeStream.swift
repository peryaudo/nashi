// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_ResponseDisposition_becomeStream(_ r: Recorder) {
    func check() { let _: URLSession.ResponseDisposition = .becomeStream }
    _ = check
    r.record("compiled", true)
}
