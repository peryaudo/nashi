// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_conforms_AcceptPolicy_SendableMetatype(_ r: Recorder) {
    func check<T: SendableMetatype>(_: T.Type) {}
    check(HTTPCookie.AcceptPolicy.self)
    r.record("compiled", true)
}
