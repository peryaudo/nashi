// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_NSURLComponents_user(_ r: Recorder) {
    let o = NSURLComponents()
    let value: String? = o.user
    _ = value
    o.user = value
    r.record("compiled", true)
}
