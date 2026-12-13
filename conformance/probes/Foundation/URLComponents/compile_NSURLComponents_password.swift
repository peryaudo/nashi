// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_NSURLComponents_password(_ r: Recorder) {
    let o = NSURLComponents()
    let value: String? = o.password
    _ = value
    o.password = value
    r.record("compiled", true)
}
