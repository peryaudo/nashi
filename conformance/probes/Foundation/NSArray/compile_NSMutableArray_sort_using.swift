// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.sort(using:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_sort_using(_ r: Recorder) {
    let f: (NSMutableArray, Selector) -> Void = { $0.sort(using: $1) }
    _ = f
    r.record("compiled", true)
}
