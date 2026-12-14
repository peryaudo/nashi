// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_HTTPCookieStorage_cookies(_ r: Recorder) {
    func check(_ instance: HTTPCookieStorage) {
        let value: [HTTPCookie]? = instance.cookies
        _ = value
    }
    r.record("compiled", true)
}
