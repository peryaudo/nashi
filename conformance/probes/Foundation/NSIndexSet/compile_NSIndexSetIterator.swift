// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSIndexSetIterator: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSIndexSetIterator(_ r: Recorder) {
    let t: NSIndexSetIterator.Type = NSIndexSetIterator.self
    _ = t
    r.record("compiled", true)
}
