// SPDX-License-Identifier: Apache-2.0
// Q9: a Swift Set<NSArray> given three arrays of numbers, two equal: its count.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

func probe_Foundation_NSArray_q9_set_of_arrays_other(_ r: Recorder) {
    let s: Set<NSArray> = [nums([1, 2]), nums([3]), nums([1, 2])]
    r.record("count", s.count)
}
