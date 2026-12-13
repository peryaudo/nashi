// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_NSURLComponents_queryItems(_ r: Recorder) {
    let o = NSURLComponents()
    let value: [URLQueryItem]? = o.queryItems
    _ = value
    o.queryItems = value
    r.record("compiled", true)
}
