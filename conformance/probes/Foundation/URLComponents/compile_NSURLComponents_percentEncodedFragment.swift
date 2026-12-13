// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_NSURLComponents_percentEncodedFragment(_ r: Recorder) {
    let o = NSURLComponents()
    let value: String? = o.percentEncodedFragment
    _ = value
    o.percentEncodedFragment = value
    r.record("compiled", true)
}
