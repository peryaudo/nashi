// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.sortedArray(comparator:), in another form than the public probe compile_NSArray_sortedArray_comparator.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_sortedArray_comparator_other(_ r: Recorder) {
    let x: [Any] = NSArray().sortedArray(comparator: { _, _ in .orderedAscending })
    _ = x
    r.record("compiled", true)
}
