// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.sort(comparator:), in another form than the public probe compile_NSMutableArray_sort_comparator.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_sort_comparator_other(_ r: Recorder) {
    let f: (NSMutableArray) -> Void = { $0.sort(comparator: { _, _ in .orderedSame }) }
    _ = f
    r.record("compiled", true)
}
