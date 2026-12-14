// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_HTTPCookiePropertyKey_init_rawValue(_ r: Recorder) {
    let make: (String) -> HTTPCookiePropertyKey = HTTPCookiePropertyKey.init(rawValue:)
    _ = make
    r.record("compiled", true)
}
