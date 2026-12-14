// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_HTTPCookie_properties(_ r: Recorder) {
    func check(_ instance: HTTPCookie) {
        let value: [HTTPCookiePropertyKey: Any]? = instance.properties
        _ = value
    }
    r.record("compiled", true)
}
