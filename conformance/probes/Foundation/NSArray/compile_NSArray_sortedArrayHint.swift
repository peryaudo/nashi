// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.sortedArrayHint: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_sortedArrayHint(_ r: Recorder) {
    let f: (NSArray) -> Data = { $0.sortedArrayHint }
    _ = f
    r.record("compiled", true)
}
