// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_HTTPCookieStringPolicy_sameSiteStrict(_ r: Recorder) {
    let value: HTTPCookieStringPolicy = HTTPCookieStringPolicy.sameSiteStrict
    _ = value
    r.record("compiled", true)
}
