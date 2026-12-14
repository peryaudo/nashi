// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_HTTPCookiePropertyKey_sameSitePolicy(_ r: Recorder) {
    let value: HTTPCookiePropertyKey = HTTPCookiePropertyKey.sameSitePolicy
    _ = value
    r.record("compiled", true)
}
