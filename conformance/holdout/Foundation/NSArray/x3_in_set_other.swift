// SPDX-License-Identifier: Apache-2.0
// X3: three arrays, two equal, in an NSSet: the count.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

func probe_Foundation_NSArray_x3_in_set_other(_ r: Recorder) {
    let s = NSSet(array: [nums([1]), nums([2, 3]), nums([2, 3])])
    r.record("count", s.count)
}
