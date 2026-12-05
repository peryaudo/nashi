// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.index(of:in:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_index_of_in(_ r: Recorder) {
    let f: (NSArray, Any, NSRange) -> Int = { $0.index(of: $1, in: $2) }
    _ = f
    r.record("compiled", true)
}
