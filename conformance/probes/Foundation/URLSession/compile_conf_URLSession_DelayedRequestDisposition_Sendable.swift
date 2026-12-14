// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_conf_URLSession_DelayedRequestDisposition_Sendable(_ r: Recorder) {
    func check<T: Sendable>(_: T.Type) {}
    check(URLSession.DelayedRequestDisposition.self)
    r.record("compiled", true)
}
