// SPDX-License-Identifier: Apache-2.0
// I12: binary search for 5 with [] on 1, 3, 5, 5, 5, 7, 9: whether the result is 2, 3 or 4.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

/// Orders two NSNumber elements by intValue, ascending.
private func byInt(_ x: Any, _ y: Any) -> ComparisonResult {
    let a = (x as! NSNumber).intValue
    let b = (y as! NSNumber).intValue
    return a < b ? .orderedAscending : (a > b ? .orderedDescending : .orderedSame)
}

func probe_Foundation_NSArray_i12_find_5_any(_ r: Recorder) {
    let a = nums([1, 3, 5, 5, 5, 7, 9])
    let i = a.index(of: 5, inSortedRange: NSRange(location: 0, length: 7), options: [], usingComparator: byInt)
    r.record("in_range", (2...4).contains(i))
}
