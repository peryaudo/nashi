// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_conforms_HTTPCookiePropertyKey_RawRepresentable(_ r: Recorder) {
    func check<T: RawRepresentable>(_: T.Type) {}
    check(HTTPCookiePropertyKey.self)
    r.record("compiled", true)
}
