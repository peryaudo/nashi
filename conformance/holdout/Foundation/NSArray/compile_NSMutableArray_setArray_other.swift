// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.setArray(_:), in another form than the public probe compile_NSMutableArray_setArray.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_setArray_other(_ r: Recorder) {
    let f: (NSMutableArray) -> ([Any]) -> Void = NSMutableArray.setArray
    _ = f
    r.record("compiled", true)
}
