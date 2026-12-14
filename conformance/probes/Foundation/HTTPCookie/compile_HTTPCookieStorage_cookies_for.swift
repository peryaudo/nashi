// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_HTTPCookieStorage_cookies_for(_ r: Recorder) {
    func check(_ storage: HTTPCookieStorage) {
        let call: (URL) -> [HTTPCookie]? = storage.cookies(for:)
        _ = call
    }
    r.record("compiled", true)
}
