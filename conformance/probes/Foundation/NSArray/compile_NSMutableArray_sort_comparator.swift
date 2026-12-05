// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.sort(comparator:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_sort_comparator(_ r: Recorder) {
    let f: (NSMutableArray) -> ((Any, Any) -> ComparisonResult) -> Void = NSMutableArray.sort(comparator:)
    _ = f
    r.record("compiled", true)
}
