// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_NSURLComponents_host(_ r: Recorder) {
    let o = NSURLComponents()
    let value: String? = o.host
    _ = value
    o.host = value
    r.record("compiled", true)
}
