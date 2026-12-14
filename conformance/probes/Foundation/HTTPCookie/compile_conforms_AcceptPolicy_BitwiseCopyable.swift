// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_conforms_AcceptPolicy_BitwiseCopyable(_ r: Recorder) {
    func check<T: BitwiseCopyable>(_: T.Type) {}
    check(HTTPCookie.AcceptPolicy.self)
    r.record("compiled", true)
}
