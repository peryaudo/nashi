// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCountedSet: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSCountedSet(_ r: Recorder) {
    let t: NSObject.Type = NSCountedSet.self
    let value: NSCountedSet = NSCountedSet()
    _ = (t, value)
    r.record("compiled", true)
}
