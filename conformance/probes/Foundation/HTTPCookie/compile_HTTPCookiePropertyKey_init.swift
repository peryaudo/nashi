// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_HTTPCookiePropertyKey_init(_ r: Recorder) {
    let make: (String) -> HTTPCookiePropertyKey = HTTPCookiePropertyKey.init(_:)
    _ = make
    r.record("compiled", true)
}
