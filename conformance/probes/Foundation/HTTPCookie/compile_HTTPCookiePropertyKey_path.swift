// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_HTTPCookiePropertyKey_path(_ r: Recorder) {
    let value: HTTPCookiePropertyKey = HTTPCookiePropertyKey.path
    _ = value
    r.record("compiled", true)
}
