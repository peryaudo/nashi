// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableOrderedSet_replaceObjects_in_with_count: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSMutableOrderedSet_replaceObjects_in_with_count(_ r: Recorder) {
    let f: (NSMutableOrderedSet, NSRange, UnsafePointer<AnyObject>?, Int) -> Void = { $0.replaceObjects(in: $1, with: $2, count: $3) }
    _ = f
    r.record("compiled", true)
}
