// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.sortedArray(options:usingComparator:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_sortedArray_options_usingComparator(_ r: Recorder) {
    let f: (NSArray) -> (NSSortOptions, (Any, Any) -> ComparisonResult) -> [Any] = NSArray.sortedArray(options:usingComparator:)
    let g: (NSArray) -> [Any] = { $0.sortedArray(options: [], usingComparator: { _, _ in .orderedSame }) }
    _ = (f, g)
    r.record("compiled", true)
}
