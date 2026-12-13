// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_NSURLComponents_path(_ r: Recorder) {
    let o = NSURLComponents()
    let value: String? = o.path
    _ = value
    o.path = value
    r.record("compiled", true)
}
