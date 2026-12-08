// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.makeIterator(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_makeIterator(_ r: Recorder) {
    let f: (NSSet) -> NSFastEnumerationIterator = { $0.makeIterator() }
    _ = f
    r.record("compiled", true)
}
