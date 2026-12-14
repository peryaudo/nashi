// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_conforms_HTTPCookie_CVarArg(_ r: Recorder) {
    func check<T: CVarArg>(_: T.Type) {}
    check(HTTPCookie.self)
    r.record("compiled", true)
}
