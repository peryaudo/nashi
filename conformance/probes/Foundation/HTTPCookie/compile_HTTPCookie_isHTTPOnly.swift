// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_HTTPCookie_isHTTPOnly(_ r: Recorder) {
    func check(_ instance: HTTPCookie) {
        let value: Bool = instance.isHTTPOnly
        _ = value
    }
    r.record("compiled", true)
}
