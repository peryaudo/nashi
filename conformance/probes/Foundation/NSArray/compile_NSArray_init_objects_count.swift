// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.init(objects:count:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_init_objects_count(_ r: Recorder) {
    let f: (UnsafePointer<AnyObject>?, Int) -> NSArray = NSArray.init(objects:count:)
    _ = f
    r.record("compiled", true)
}
