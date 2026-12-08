// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSNull: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSNull(_ r: Recorder) {
    let t: NSObject.Type = NSNull.self
    let value: NSNull = NSNull()
    _ = (t, value)
    r.record("compiled", true)
}
