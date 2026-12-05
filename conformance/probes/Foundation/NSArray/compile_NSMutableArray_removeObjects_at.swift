// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.removeObjects(at:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_removeObjects_at(_ r: Recorder) {
    let f: (NSMutableArray, IndexSet) -> Void = { $0.removeObjects(at: $1) }
    _ = f
    r.record("compiled", true)
}
