// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_NSURLComponents_rangeOfPassword(_ r: Recorder) {
    let o = NSURLComponents()
    let value: NSRange = o.rangeOfPassword
    _ = value
    r.record("compiled", true)
}
