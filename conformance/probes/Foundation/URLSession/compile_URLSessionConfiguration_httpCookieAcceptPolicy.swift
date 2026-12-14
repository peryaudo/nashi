// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionConfiguration_httpCookieAcceptPolicy(_ r: Recorder) {
    func check(_ value: URLSessionConfiguration, _ input: HTTPCookie.AcceptPolicy) {
        let _: HTTPCookie.AcceptPolicy = value.httpCookieAcceptPolicy
        value.httpCookieAcceptPolicy = input
    }
    _ = check
    r.record("compiled", true)
}
