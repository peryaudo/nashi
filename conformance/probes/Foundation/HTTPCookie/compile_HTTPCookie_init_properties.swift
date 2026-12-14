// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_HTTPCookie_init_properties(_ r: Recorder) {
    let make: ([HTTPCookiePropertyKey: Any]) -> HTTPCookie? = HTTPCookie.init(properties:)
    _ = make
    r.record("compiled", true)
}
