// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.addingObjects(from:), in another form than the public probe compile_NSArray_addingObjects_from.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_addingObjects_from_other(_ r: Recorder) {
    let x: [Any] = NSArray().addingObjects(from: [NSObject()])
    _ = x
    r.record("compiled", true)
}
