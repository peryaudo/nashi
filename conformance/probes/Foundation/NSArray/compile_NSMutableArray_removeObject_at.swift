// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.removeObject(at:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_removeObject_at(_ r: Recorder) {
    let f: (NSMutableArray, Int) -> Void = { $0.removeObject(at: $1) }
    _ = f
    r.record("compiled", true)
}
