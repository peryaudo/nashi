// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_NSURLComponents_fragment(_ r: Recorder) {
    let o = NSURLComponents()
    let value: String? = o.fragment
    _ = value
    o.fragment = value
    r.record("compiled", true)
}
