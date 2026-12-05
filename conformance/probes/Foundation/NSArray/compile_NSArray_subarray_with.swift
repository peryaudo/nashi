// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.subarray(with:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_subarray_with(_ r: Recorder) {
    let f: (NSArray, NSRange) -> [Any] = { $0.subarray(with: $1) }
    _ = f
    r.record("compiled", true)
}
