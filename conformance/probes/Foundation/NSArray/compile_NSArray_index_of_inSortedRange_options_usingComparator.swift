// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.index(of:inSortedRange:options:usingComparator:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_index_of_inSortedRange_options_usingComparator(_ r: Recorder) {
    let f: (NSArray) -> (Any, NSRange, NSBinarySearchingOptions, (Any, Any) -> ComparisonResult) -> Int = NSArray.index(of:inSortedRange:options:usingComparator:)
    let g: (NSArray, Any) -> Int = { $0.index(of: $1, inSortedRange: NSRange(location: 0, length: 0), usingComparator: { _, _ in .orderedSame }) }
    _ = (f, g)
    r.record("compiled", true)
}
