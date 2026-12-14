// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_AcceptPolicy_init_rawValue(_ r: Recorder) {
    let make: (UInt) -> HTTPCookie.AcceptPolicy? = HTTPCookie.AcceptPolicy.init(rawValue:)
    _ = make
    r.record("compiled", true)
}
