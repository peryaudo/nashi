// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_NSURLComponents_percentEncodedPath(_ r: Recorder) {
    let o = NSURLComponents()
    let value: String? = o.percentEncodedPath
    _ = value
    o.percentEncodedPath = value
    r.record("compiled", true)
}
