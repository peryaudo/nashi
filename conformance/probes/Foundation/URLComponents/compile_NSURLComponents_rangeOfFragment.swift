// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_NSURLComponents_rangeOfFragment(_ r: Recorder) {
    let o = NSURLComponents()
    let value: NSRange = o.rangeOfFragment
    _ = value
    r.record("compiled", true)
}
