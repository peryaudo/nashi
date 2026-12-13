// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_NSURLComponents_encodedHost(_ r: Recorder) {
    let o = NSURLComponents()
    let value: String? = o.encodedHost
    _ = value
    o.encodedHost = value
    r.record("compiled", true)
}
