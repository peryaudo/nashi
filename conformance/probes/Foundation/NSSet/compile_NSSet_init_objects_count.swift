// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.init(objects:count:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_init_objects_count(_ r: Recorder) {
    let f: (UnsafePointer<AnyObject>?, Int) -> NSSet = NSSet.init(objects:count:)
    _ = f
    r.record("compiled", true)
}
