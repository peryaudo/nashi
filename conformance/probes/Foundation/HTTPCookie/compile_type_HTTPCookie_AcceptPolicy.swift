// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_type_HTTPCookie_AcceptPolicy(_ r: Recorder) {
    let type: HTTPCookie.AcceptPolicy.Type = HTTPCookie.AcceptPolicy.self
    _ = type
    r.record("compiled", true)
}
