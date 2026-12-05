// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.objects(at:), in another form than the public probe compile_NSArray_objects_at.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_objects_at_other(_ r: Recorder) {
    let x: [Any] = NSArray().objects(at: IndexSet())
    _ = x
    r.record("compiled", true)
}
