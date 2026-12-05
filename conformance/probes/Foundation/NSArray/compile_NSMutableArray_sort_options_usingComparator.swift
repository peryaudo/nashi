// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.sort(options:usingComparator:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_sort_options_usingComparator(_ r: Recorder) {
    let f: (NSMutableArray) -> (NSSortOptions, (Any, Any) -> ComparisonResult) -> Void = NSMutableArray.sort(options:usingComparator:)
    let g: (NSMutableArray) -> Void = { $0.sort(options: [], usingComparator: { _, _ in .orderedSame }) }
    _ = (f, g)
    r.record("compiled", true)
}
