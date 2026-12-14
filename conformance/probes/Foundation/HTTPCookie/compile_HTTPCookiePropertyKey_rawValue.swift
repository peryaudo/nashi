// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_HTTPCookiePropertyKey_rawValue(_ r: Recorder) {
    func check(_ instance: HTTPCookiePropertyKey) {
        let value: String = instance.rawValue
        _ = value
    }
    r.record("compiled", true)
}
