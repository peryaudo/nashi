// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.remove(_:in:), in another form than the public probe compile_NSMutableArray_remove_in.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_remove_in_other(_ r: Recorder) {
    let m = NSMutableArray()
    m.remove(NSObject(), in: NSRange(location: 0, length: 0))
    r.record("compiled", true)
}
