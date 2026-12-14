// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_HTTPCookiePropertyKey_comment(_ r: Recorder) {
    let value: HTTPCookiePropertyKey = HTTPCookiePropertyKey.comment
    _ = value
    r.record("compiled", true)
}
