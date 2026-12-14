// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_DelayedRequestDisposition_useNewRequest(_ r: Recorder) {
    func check() { let _: URLSession.DelayedRequestDisposition = .useNewRequest }
    _ = check
    r.record("compiled", true)
}
