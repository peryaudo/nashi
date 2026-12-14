// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_conforms_HTTPCookieStorage_Sendable(_ r: Recorder) {
    func check<T: Sendable>(_: T.Type) {}
    check(HTTPCookieStorage.self)
    r.record("compiled", true)
}
