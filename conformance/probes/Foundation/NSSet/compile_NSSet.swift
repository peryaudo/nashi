// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet(_ r: Recorder) {
    let t: NSObject.Type = NSSet.self
    let value: NSSet = NSSet()
    _ = (t, value)
    r.record("compiled", true)
}
