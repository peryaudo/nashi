// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_NSURLComponents_scheme(_ r: Recorder) {
    let o = NSURLComponents()
    let value: String? = o.scheme
    _ = value
    o.scheme = value
    r.record("compiled", true)
}
