// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.init(objects:count:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_init_objects_count(_ r: Recorder) {
    let f: (UnsafePointer<AnyObject>, Int) -> NSMutableArray = { NSMutableArray(objects: $0, count: $1) }
    _ = f
    r.record("compiled", true)
}
