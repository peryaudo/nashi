// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_conforms_HTTPCookieStringPolicy_RawRepresentable(_ r: Recorder) {
    func check<T: RawRepresentable>(_: T.Type) {}
    check(HTTPCookieStringPolicy.self)
    r.record("compiled", true)
}
