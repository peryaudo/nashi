// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_HTTPCookie_value(_ r: Recorder) {
    func check(_ instance: HTTPCookie) {
        let value: String = instance.value
        _ = value
    }
    r.record("compiled", true)
}
