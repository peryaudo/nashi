// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_DelayedRequestDisposition_continueLoading(_ r: Recorder) {
    func check() { let _: URLSession.DelayedRequestDisposition = .continueLoading }
    _ = check
    r.record("compiled", true)
}
