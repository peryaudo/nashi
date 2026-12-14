// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_HTTPCookieStorage_sortedCookies_using(_ r: Recorder) {
    func check(_ storage: HTTPCookieStorage) {
        let call: ([NSSortDescriptor]) -> [HTTPCookie] = storage.sortedCookies(using:)
        _ = call
    }
    r.record("compiled", true)
}
