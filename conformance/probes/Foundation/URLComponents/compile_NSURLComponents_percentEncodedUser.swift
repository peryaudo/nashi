// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_NSURLComponents_percentEncodedUser(_ r: Recorder) {
    let o = NSURLComponents()
    let value: String? = o.percentEncodedUser
    _ = value
    o.percentEncodedUser = value
    r.record("compiled", true)
}
