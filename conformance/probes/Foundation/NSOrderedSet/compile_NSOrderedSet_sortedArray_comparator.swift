// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_sortedArray_comparator: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_sortedArray_comparator(_ r: Recorder) {
    let f: (NSOrderedSet, (Any, Any) -> ComparisonResult) -> [Any] = { $0.sortedArray(comparator: $1) }
    _ = f
    r.record("compiled", true)
}
