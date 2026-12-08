// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSIndexSetIterator.next(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSIndexSetIterator_next(_ r: Recorder) {
    var it = NSIndexSet(index: 1).makeIterator()
    let v: Int? = it.next()
    _ = v
    r.record("compiled", true)
}
