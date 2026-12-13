// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_NSURLComponents_rangeOfHost(_ r: Recorder) {
    let o = NSURLComponents()
    let value: NSRange = o.rangeOfHost
    _ = value
    r.record("compiled", true)
}
