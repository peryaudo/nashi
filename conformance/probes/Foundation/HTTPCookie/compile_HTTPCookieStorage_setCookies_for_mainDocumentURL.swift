// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_HTTPCookieStorage_setCookies_for_mainDocumentURL(_ r: Recorder) {
    func check(_ storage: HTTPCookieStorage) {
        let call: ([HTTPCookie], URL?, URL?) -> Void = storage.setCookies(_:for:mainDocumentURL:)
        _ = call
    }
    r.record("compiled", true)
}
