// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.makeIterator(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_makeIterator(_ r: Recorder) {
    let f: (NSArray) -> NSFastEnumerationIterator = { $0.makeIterator() }
    _ = f
    r.record("compiled", true)
}
