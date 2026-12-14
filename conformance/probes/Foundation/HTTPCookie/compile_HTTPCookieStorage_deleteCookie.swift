// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_HTTPCookieStorage_deleteCookie(_ r: Recorder) {
    func check(_ storage: HTTPCookieStorage) {
        let call: (HTTPCookie) -> Void = storage.deleteCookie(_:)
        _ = call
    }
    r.record("compiled", true)
}
