// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_HTTPCookieStringPolicy_rawValue(_ r: Recorder) {
    func check(_ instance: HTTPCookieStringPolicy) {
        let value: String = instance.rawValue
        _ = value
    }
    r.record("compiled", true)
}
