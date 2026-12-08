// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.init(objects:count:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_init_objects_count_2(_ r: Recorder) {
    let f: (UnsafePointer<AnyObject>, Int) -> NSSet = { NSSet(objects: $0, count: $1) }
    _ = f
    r.record("compiled", true)
}
