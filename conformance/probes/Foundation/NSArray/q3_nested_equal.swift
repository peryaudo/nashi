// SPDX-License-Identifier: Apache-2.0
// Q3: [[1, 2], [3]] against the same built separately.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

func probe_Foundation_NSArray_q3_nested_equal(_ r: Recorder) {
    let a = NSArray(array: [nums([1, 2]), nums([3])])
    let b = NSArray(array: [nums([1, 2]), nums([3])])
    r.record("equal", a.isEqual(to: b as! [Any]))
}
