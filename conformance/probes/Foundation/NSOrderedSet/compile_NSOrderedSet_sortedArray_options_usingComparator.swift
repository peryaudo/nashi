// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_sortedArray_options_usingComparator: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_sortedArray_options_usingComparator(_ r: Recorder) {
    let f: (NSOrderedSet, NSSortOptions, (Any, Any) -> ComparisonResult) -> [Any] = { $0.sortedArray(options: $1, usingComparator: $2) }
    _ = f
    r.record("compiled", true)
}
