// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_HTTPCookiePropertyKey_maximumAge(_ r: Recorder) {
    let value: HTTPCookiePropertyKey = HTTPCookiePropertyKey.maximumAge
    _ = value
    r.record("compiled", true)
}
