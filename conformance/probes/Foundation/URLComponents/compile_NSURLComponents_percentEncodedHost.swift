// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_NSURLComponents_percentEncodedHost(_ r: Recorder) {
    let o = NSURLComponents()
    let value: String? = o.percentEncodedHost
    _ = value
    o.percentEncodedHost = value
    r.record("compiled", true)
}
