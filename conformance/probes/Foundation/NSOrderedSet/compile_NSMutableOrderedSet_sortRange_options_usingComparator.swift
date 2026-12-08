// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableOrderedSet_sortRange_options_usingComparator: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSMutableOrderedSet_sortRange_options_usingComparator(_ r: Recorder) {
    let f: (NSMutableOrderedSet, NSRange, NSSortOptions, (Any, Any) -> ComparisonResult) -> Void = { $0.sortRange($1, options: $2, usingComparator: $3) }
    _ = f
    r.record("compiled", true)
}
