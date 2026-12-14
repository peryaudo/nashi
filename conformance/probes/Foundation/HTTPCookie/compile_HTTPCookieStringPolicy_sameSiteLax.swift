// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_HTTPCookieStringPolicy_sameSiteLax(_ r: Recorder) {
    let value: HTTPCookieStringPolicy = HTTPCookieStringPolicy.sameSiteLax
    _ = value
    r.record("compiled", true)
}
