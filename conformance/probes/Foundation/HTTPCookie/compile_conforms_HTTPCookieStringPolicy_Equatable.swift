// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_conforms_HTTPCookieStringPolicy_Equatable(_ r: Recorder) {
    func check<T: Equatable>(_: T.Type) {}
    check(HTTPCookieStringPolicy.self)
    r.record("compiled", true)
}
