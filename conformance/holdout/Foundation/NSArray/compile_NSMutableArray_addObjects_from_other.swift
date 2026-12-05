// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.addObjects(from:), in another form than the public probe compile_NSMutableArray_addObjects_from.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_addObjects_from_other(_ r: Recorder) {
    let m = NSMutableArray()
    m.addObjects(from: [NSObject()])
    r.record("compiled", true)
}
