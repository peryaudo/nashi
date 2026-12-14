// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_AcceptPolicy_rawValue(_ r: Recorder) {
    func check(_ instance: HTTPCookie.AcceptPolicy) {
        let value: UInt = instance.rawValue
        _ = value
    }
    r.record("compiled", true)
}
