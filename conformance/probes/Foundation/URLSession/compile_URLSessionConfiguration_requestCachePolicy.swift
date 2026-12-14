// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionConfiguration_requestCachePolicy(_ r: Recorder) {
    func check(_ value: URLSessionConfiguration, _ input: NSURLRequest.CachePolicy) {
        let _: NSURLRequest.CachePolicy = value.requestCachePolicy
        value.requestCachePolicy = input
    }
    _ = check
    r.record("compiled", true)
}
