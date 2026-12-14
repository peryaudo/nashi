// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_conforms_AcceptPolicy_Sendable(_ r: Recorder) {
    func check<T: Sendable>(_: T.Type) {}
    check(HTTPCookie.AcceptPolicy.self)
    r.record("compiled", true)
}
