// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_HTTPCookie(_ r: Recorder) {
    let type: NSObject.Type = HTTPCookie.self
    _ = type
    r.record("compiled", true)
}
