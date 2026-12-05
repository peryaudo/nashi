// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.removeObjects(in:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_removeObjects_in(_ r: Recorder) {
    let f: (NSMutableArray, [Any]) -> Void = { $0.removeObjects(in: $1) }
    _ = f
    r.record("compiled", true)
}
