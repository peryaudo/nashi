// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_HTTPCookieStorage(_ r: Recorder) {
    let type: NSObject.Type = HTTPCookieStorage.self
    _ = type
    r.record("compiled", true)
}
