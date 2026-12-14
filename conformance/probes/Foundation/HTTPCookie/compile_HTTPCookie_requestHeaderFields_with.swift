// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_HTTPCookie_requestHeaderFields_with(_ r: Recorder) {
    let call: ([HTTPCookie]) -> [String: String] = HTTPCookie.requestHeaderFields(with:)
    _ = call
    r.record("compiled", true)
}
