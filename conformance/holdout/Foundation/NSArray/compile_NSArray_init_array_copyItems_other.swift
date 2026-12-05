// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.init(array:copyItems:), in another form than the public probe compile_NSArray_init_array_copyItems.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_init_array_copyItems_other(_ r: Recorder) {
    let a: NSArray = NSArray(array: [Any](), copyItems: true)
    _ = a
    r.record("compiled", true)
}
