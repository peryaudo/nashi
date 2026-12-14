// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_HTTPCookiePropertyKey_name(_ r: Recorder) {
    let value: HTTPCookiePropertyKey = HTTPCookiePropertyKey.name
    _ = value
    r.record("compiled", true)
}
