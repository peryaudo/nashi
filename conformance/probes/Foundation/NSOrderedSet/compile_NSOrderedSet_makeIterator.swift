// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_makeIterator: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_makeIterator(_ r: Recorder) {
    let f: (NSOrderedSet) -> NSFastEnumerationIterator = { $0.makeIterator() }
    _ = f
    r.record("compiled", true)
}
