// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.sort(_:context:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_sort_context(_ r: Recorder) {
    let f: (NSMutableArray, UnsafeMutableRawPointer?) -> Void = { $0.sort({ _, _, _ in 0 }, context: $1) }
    _ = f
    r.record("compiled", true)
}
