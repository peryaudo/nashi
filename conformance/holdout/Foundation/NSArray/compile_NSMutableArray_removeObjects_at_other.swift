// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.removeObjects(at:), in another form than the public probe compile_NSMutableArray_removeObjects_at.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_removeObjects_at_other(_ r: Recorder) {
    let f: (NSMutableArray) -> (IndexSet) -> Void = NSMutableArray.removeObjects(at:)
    _ = f
    r.record("compiled", true)
}
