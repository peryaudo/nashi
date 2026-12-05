// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.index(of:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_index_of(_ r: Recorder) {
    let f: (NSArray, Any) -> Int = { $0.index(of: $1) }
    _ = f
    r.record("compiled", true)
}
