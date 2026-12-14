// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_HTTPCookieStorage_removeCookies_since(_ r: Recorder) {
    func check(_ storage: HTTPCookieStorage) {
        let call: (Date) -> Void = storage.removeCookies(since:)
        _ = call
    }
    r.record("compiled", true)
}
