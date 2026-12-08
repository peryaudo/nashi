// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSIndexSet.makeIterator(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSIndexSet_makeIterator(_ r: Recorder) {
    let f: (NSIndexSet) -> NSIndexSetIterator = { $0.makeIterator() }
    _ = f
    r.record("compiled", true)
}
