// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_type_HTTPCookieStringPolicy(_ r: Recorder) {
    let type: HTTPCookieStringPolicy.Type = HTTPCookieStringPolicy.self
    _ = type
    r.record("compiled", true)
}
