// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_HTTPCookie_cookies_withResponseHeaderFields_for(_ r: Recorder) {
    let call: ([String: String], URL) -> [HTTPCookie] = HTTPCookie.cookies(withResponseHeaderFields:for:)
    _ = call
    r.record("compiled", true)
}
