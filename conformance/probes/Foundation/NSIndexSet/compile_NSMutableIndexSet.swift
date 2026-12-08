// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableIndexSet: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSMutableIndexSet(_ r: Recorder) {
    let t: NSMutableIndexSet.Type = NSMutableIndexSet.self
    _ = t
    r.record("compiled", true)
}
