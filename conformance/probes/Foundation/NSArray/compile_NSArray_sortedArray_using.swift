// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.sortedArray(using:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_sortedArray_using(_ r: Recorder) {
    let f: (NSArray, Selector) -> [Any] = { $0.sortedArray(using: $1) }
    _ = f
    r.record("compiled", true)
}
