// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.init(objects:count:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_init_objects_count_2(_ r: Recorder) {
    let f: (UnsafePointer<AnyObject>, Int) -> NSArray = { NSArray(objects: $0, count: $1) }
    _ = f
    r.record("compiled", true)
}
