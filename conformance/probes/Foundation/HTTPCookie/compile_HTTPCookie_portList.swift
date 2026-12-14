// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_HTTPCookie_portList(_ r: Recorder) {
    func check(_ instance: HTTPCookie) {
        let value: [NSNumber]? = instance.portList
        _ = value
    }
    r.record("compiled", true)
}
