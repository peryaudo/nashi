// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableOrderedSet_add_count: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSMutableOrderedSet_add_count(_ r: Recorder) {
    let f: (NSMutableOrderedSet, UnsafePointer<AnyObject>?, Int) -> Void = { $0.add($1, count: $2) }
    _ = f
    r.record("compiled", true)
}
