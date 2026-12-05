// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.removeAllObjects(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_removeAllObjects(_ r: Recorder) {
    let f: (NSMutableArray) -> () -> Void = NSMutableArray.removeAllObjects
    _ = f
    r.record("compiled", true)
}
