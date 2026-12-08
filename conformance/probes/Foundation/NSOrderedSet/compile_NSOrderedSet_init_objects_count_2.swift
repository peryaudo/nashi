// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_init_objects_count_2: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_init_objects_count_2(_ r: Recorder) {
    let f: (UnsafePointer<AnyObject>?, Int) -> NSOrderedSet = { NSOrderedSet(objects: $0, count: $1) }
    _ = f
    r.record("compiled", true)
}
