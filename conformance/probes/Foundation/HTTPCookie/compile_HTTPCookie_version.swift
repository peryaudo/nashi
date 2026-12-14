// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_HTTPCookie_version(_ r: Recorder) {
    func check(_ instance: HTTPCookie) {
        let value: Int = instance.version
        _ = value
    }
    r.record("compiled", true)
}
