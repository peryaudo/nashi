// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_HTTPCookie_domain(_ r: Recorder) {
    func check(_ instance: HTTPCookie) {
        let value: String = instance.domain
        _ = value
    }
    r.record("compiled", true)
}
