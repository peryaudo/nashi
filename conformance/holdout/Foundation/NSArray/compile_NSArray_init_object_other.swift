// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.init(object:), in another form than the public probe compile_NSArray_init_object.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_init_object_other(_ r: Recorder) {
    let a: NSArray = NSArray(object: NSObject())
    _ = a
    r.record("compiled", true)
}
