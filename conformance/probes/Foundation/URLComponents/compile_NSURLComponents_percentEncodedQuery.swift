// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_NSURLComponents_percentEncodedQuery(_ r: Recorder) {
    let o = NSURLComponents()
    let value: String? = o.percentEncodedQuery
    _ = value
    o.percentEncodedQuery = value
    r.record("compiled", true)
}
