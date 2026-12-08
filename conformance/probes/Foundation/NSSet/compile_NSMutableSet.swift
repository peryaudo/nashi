// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableSet: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSMutableSet(_ r: Recorder) {
    let t: NSObject.Type = NSMutableSet.self
    let value: NSMutableSet = NSMutableSet()
    _ = (t, value)
    r.record("compiled", true)
}
