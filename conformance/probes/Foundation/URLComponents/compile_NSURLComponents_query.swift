// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_NSURLComponents_query(_ r: Recorder) {
    let o = NSURLComponents()
    let value: String? = o.query
    _ = value
    o.query = value
    r.record("compiled", true)
}
