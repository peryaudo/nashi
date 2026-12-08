// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableOrderedSet_sort_comparator: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSMutableOrderedSet_sort_comparator(_ r: Recorder) {
    let f: (NSMutableOrderedSet, (Any, Any) -> ComparisonResult) -> Void = { $0.sort(comparator: $1) }
    _ = f
    r.record("compiled", true)
}
