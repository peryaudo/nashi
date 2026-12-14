// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_conf_URLSessionTask_State_RawRepresentable(_ r: Recorder) {
    func check<T: RawRepresentable>(_: T.Type) {}
    check(URLSessionTask.State.self)
    r.record("compiled", true)
}
