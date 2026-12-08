// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSIndexSet: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSIndexSet(_ r: Recorder) {
    let t: NSIndexSet.Type = NSIndexSet.self
    _ = t
    r.record("compiled", true)
}
