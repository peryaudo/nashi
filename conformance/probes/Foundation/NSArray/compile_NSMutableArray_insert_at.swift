// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.insert(_:at:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_insert_at(_ r: Recorder) {
    let f: (NSMutableArray, [Any], IndexSet) -> Void = { $0.insert($1, at: $2) }
    _ = f
    r.record("compiled", true)
}
