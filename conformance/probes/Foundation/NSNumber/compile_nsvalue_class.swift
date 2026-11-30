// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_nsvalue_class(_ r: Recorder) {
    func upcast(_ v: NSValue) -> NSObject { v }
    let t: NSValue.Type = NSValue.self
    _ = t
    _ = upcast
    r.record("compiled", true)
}
