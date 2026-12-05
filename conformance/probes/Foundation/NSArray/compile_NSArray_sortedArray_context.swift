// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.sortedArray(_:context:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_sortedArray_context(_ r: Recorder) {
    let f: (NSArray, UnsafeMutableRawPointer?) -> [Any] = { $0.sortedArray({ _, _, _ in 0 }, context: $1) }
    _ = f
    r.record("compiled", true)
}
