// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_NSURLComponents_port(_ r: Recorder) {
    let o = NSURLComponents()
    let value: NSNumber? = o.port
    _ = value
    o.port = value
    r.record("compiled", true)
}
