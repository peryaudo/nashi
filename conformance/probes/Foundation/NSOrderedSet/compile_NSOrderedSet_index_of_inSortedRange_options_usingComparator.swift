// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_index_of_inSortedRange_options_usingComparator: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_index_of_inSortedRange_options_usingComparator(_ r: Recorder) {
    let f: (NSOrderedSet, Any, NSRange, NSBinarySearchingOptions, (Any, Any) -> ComparisonResult) -> Int = { $0.index(of: $1, inSortedRange: $2, options: $3, usingComparator: $4) }
    _ = f
    r.record("compiled", true)
}
