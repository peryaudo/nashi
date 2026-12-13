// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_NSURLComponents_percentEncodedPassword(_ r: Recorder) {
    let o = NSURLComponents()
    let value: String? = o.percentEncodedPassword
    _ = value
    o.percentEncodedPassword = value
    r.record("compiled", true)
}
