// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionConfiguration_urlCache(_ r: Recorder) {
    func check(_ value: URLSessionConfiguration, _ input: URLCache?) {
        let _: URLCache? = value.urlCache
        value.urlCache = input
    }
    _ = check
    r.record("compiled", true)
}
