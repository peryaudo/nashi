// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_type_HTTPCookiePropertyKey(_ r: Recorder) {
    let type: HTTPCookiePropertyKey.Type = HTTPCookiePropertyKey.self
    _ = type
    r.record("compiled", true)
}
