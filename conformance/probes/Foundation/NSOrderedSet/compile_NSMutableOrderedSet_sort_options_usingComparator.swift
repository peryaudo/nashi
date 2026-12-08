// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableOrderedSet_sort_options_usingComparator: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSMutableOrderedSet_sort_options_usingComparator(_ r: Recorder) {
    let f: (NSMutableOrderedSet, NSSortOptions, (Any, Any) -> ComparisonResult) -> Void = { $0.sort(options: $1, usingComparator: $2) }
    _ = f
    r.record("compiled", true)
}
