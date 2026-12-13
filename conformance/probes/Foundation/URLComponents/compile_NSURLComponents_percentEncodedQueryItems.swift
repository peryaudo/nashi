// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_NSURLComponents_percentEncodedQueryItems(_ r: Recorder) {
    let o = NSURLComponents()
    let value: [URLQueryItem]? = o.percentEncodedQueryItems
    _ = value
    o.percentEncodedQueryItems = value
    r.record("compiled", true)
}
