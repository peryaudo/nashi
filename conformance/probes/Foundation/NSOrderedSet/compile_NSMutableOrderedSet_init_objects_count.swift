// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableOrderedSet_init_objects_count: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSMutableOrderedSet_init_objects_count(_ r: Recorder) {
    let f: (UnsafePointer<AnyObject>, Int) -> NSMutableOrderedSet = { NSMutableOrderedSet(objects: $0, count: $1) }
    _ = f
    r.record("compiled", true)
}
