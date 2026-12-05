// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.sortedArray(comparator:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_sortedArray_comparator(_ r: Recorder) {
    let f: (NSArray) -> ((Any, Any) -> ComparisonResult) -> [Any] = NSArray.sortedArray(comparator:)
    _ = f
    r.record("compiled", true)
}
