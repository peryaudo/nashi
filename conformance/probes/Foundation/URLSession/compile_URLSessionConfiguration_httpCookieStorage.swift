// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionConfiguration_httpCookieStorage(_ r: Recorder) {
    func check(_ value: URLSessionConfiguration, _ input: HTTPCookieStorage?) {
        let _: HTTPCookieStorage? = value.httpCookieStorage
        value.httpCookieStorage = input
    }
    _ = check
    r.record("compiled", true)
}
