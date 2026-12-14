// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_HTTPCookieStorage_shared(_ r: Recorder) {
    let value: HTTPCookieStorage = HTTPCookieStorage.shared
    _ = value
    r.record("compiled", true)
}
