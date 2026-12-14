// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.insert(_:at:), in another form than the public probe compile_NSMutableArray_insert_at_2.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_insert_at_2_other(_ r: Recorder) {
    let m = NSMutableArray()
    m.insert("z", at: 0)
    r.record("compiled", true)
}
